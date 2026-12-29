import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/appointment_model.dart';
import '../models/payment_models.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';
import 'notification_repository.dart';

/// Firestore repository for `transactions` and `refunds`.
/// Revenue strictly reflects collected amounts on `Paid` / `Partially Paid` records.
class PaymentRepository {
  PaymentRepository._();

  static final PaymentRepository instance = PaymentRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _txRef =>
      _firestore.collection('transactions');

  CollectionReference<Map<String, dynamic>> get _refundRef =>
      _firestore.collection('refunds');

  CollectionReference<Map<String, dynamic>> get _apptRef =>
      _firestore.collection('appointments');

  Stream<List<PaymentTransactionModel>> streamAllTransactions() {
    return _txRef.snapshots().map((snap) {
      final list = snap.docs.map(PaymentTransactionModel.fromDocument).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Stream<List<PaymentTransactionModel>> streamCustomerTransactions(
    String userId,
  ) {
    if (userId.isEmpty) return Stream.value(const []);
    return _txRef.where('userId', isEqualTo: userId).snapshots().map((snap) {
      final list = snap.docs.map(PaymentTransactionModel.fromDocument).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Stream<List<RefundRequestModel>> streamRefunds() {
    return _refundRef.snapshots().map((snap) {
      final list = snap.docs.map(RefundRequestModel.fromDocument).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Future<RepositoryResult<PaymentTransactionModel>> recordTransaction({
    required String userId,
    required String customerName,
    required String serviceName,
    String categoryName = 'General',
    String appointmentId = '',
    String purchasedPackageId = '',
    String itemType = 'manual',
    required String method,
    required int amount,
    required int paidAmount,
    required String status,
    String? receiptNumber,
    String notes = '',
  }) async {
    try {
      final now = DateTime.now();
      final receipt =
          receiptNumber ?? 'HEER-${now.millisecondsSinceEpoch}';
      final tx = PaymentTransactionModel(
        id: '',
        receiptNumber: receipt,
        userId: userId,
        customerName: customerName,
        appointmentId: appointmentId,
        purchasedPackageId: purchasedPackageId,
        itemType: itemType,
        serviceName: serviceName,
        categoryName: categoryName,
        method: method,
        amount: amount,
        paidAmount: paidAmount,
        status: status,
        date: now,
        notes: notes,
      );
      final docRef = await _txRef.add(tx.toMap(isNew: true));
      await AuditLogRepository.instance.log(
        action: 'RECORD_PAYMENT',
        targetType: 'transaction',
        targetId: docRef.id,
        details:
            '$customerName • $serviceName • Rs. $paidAmount/$amount ($status)',
      );
      return RepositoryResult.ok(
        PaymentTransactionModel(
          id: docRef.id,
          receiptNumber: receipt,
          userId: userId,
          customerName: customerName,
          appointmentId: appointmentId,
          purchasedPackageId: purchasedPackageId,
          itemType: itemType,
          serviceName: serviceName,
          categoryName: categoryName,
          method: method,
          amount: amount,
          paidAmount: paidAmount,
          status: status,
          date: now,
          notes: notes,
        ),
      );
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not record payment.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not record payment.');
    }
  }

  Future<RepositoryResult<void>> updatePaymentStatus({
    required PaymentTransactionModel tx,
    required String newStatus,
    int? paidAmount,
  }) async {
    try {
      final resolvedPaid = paidAmount ??
          (newStatus == PaymentStatus.paid
              ? tx.amount
              : (newStatus == PaymentStatus.partiallyPaid
                  ? tx.paidAmount
                  : 0));
      await _txRef.doc(tx.id).update({
        'status': newStatus,
        'paidAmount': resolvedPaid,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (tx.appointmentId.isNotEmpty) {
        await _apptRef.doc(tx.appointmentId).update({
          'paymentStatus': newStatus,
          'paidAmount': resolvedPaid.toDouble(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await AuditLogRepository.instance.log(
        action: 'UPDATE_PAYMENT_STATUS',
        targetType: 'transaction',
        targetId: tx.id,
        details:
            'Changed ${tx.receiptNumber} (${tx.customerName}) to $newStatus (Rs. $resolvedPaid)',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not update payment.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not update payment.');
    }
  }

  Future<RepositoryResult<void>> createRefundRequest({
    required PaymentTransactionModel transaction,
    required int amount,
    required String reason,
  }) async {
    try {
      if (amount <= 0 || amount > transaction.collectedAmount) {
        return const RepositoryResult.failure(
          'Refund amount must not exceed collected payment amount.',
        );
      }
      final req = RefundRequestModel(
        id: '',
        transactionId: transaction.id,
        receiptNumber: transaction.receiptNumber,
        userId: transaction.userId,
        customerName: transaction.customerName,
        serviceName: transaction.serviceName,
        paymentMethod: transaction.method,
        transactionAmount: transaction.amount,
        amount: amount,
        reason: reason,
        status: 'Pending',
        date: DateTime.now(),
      );
      final docRef = await _refundRef.add(req.toMap(isNew: true));
      await AuditLogRepository.instance.log(
        action: 'CREATE_REFUND_REQUEST',
        targetType: 'refund',
        targetId: docRef.id,
        details:
            'Requested Rs. $amount refund for ${transaction.customerName} (${transaction.serviceName})',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not create refund request.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not create refund request.');
    }
  }

  Future<RepositoryResult<void>> processRefund({
    required RefundRequestModel refund,
    required bool approve,
    required String processedBy,
  }) async {
    try {
      final status = approve ? 'Approved' : 'Rejected';
      final batch = _firestore.batch();
      batch.update(_refundRef.doc(refund.id), {
        'status': status,
        'processedBy': processedBy,
        'processedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (approve && refund.transactionId.isNotEmpty) {
        batch.update(_txRef.doc(refund.transactionId), {
          'status': PaymentStatus.refunded,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      if (approve && refund.transactionId.isNotEmpty) {
        final txDoc = await _txRef.doc(refund.transactionId).get();
        final apptId = txDoc.data()?['appointmentId'] as String? ?? '';
        if (apptId.isNotEmpty) {
          await _apptRef.doc(apptId).update({
            'paymentStatus': PaymentStatus.refunded,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      if (refund.userId.isNotEmpty) {
        await NotificationRepository.instance.sendNotification(
          title: approve ? 'Refund Approved' : 'Refund Rejected',
          message: approve
              ? 'Your refund of Rs. ${refund.amount} for ${refund.serviceName} has been approved.'
              : 'Your refund request for ${refund.serviceName} could not be approved.',
          audience: 'Individual',
          targetUserId: refund.userId,
          targetUserName: refund.customerName,
          category: 'Payment',
        );
      }

      await AuditLogRepository.instance.log(
        action: approve ? 'APPROVE_REFUND' : 'REJECT_REFUND',
        targetType: 'refund',
        targetId: refund.id,
        details:
            '$status refund of Rs. ${refund.amount} for ${refund.customerName}',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not process refund.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not process refund.');
    }
  }
}
