import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/package_model.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Firestore CRUD & streams for `packages` and `purchasedPackages`.
class PackageRepository {
  PackageRepository._();

  static final PackageRepository instance = PackageRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _packagesRef =>
      _firestore.collection('packages');

  CollectionReference<Map<String, dynamic>> get _purchasedRef =>
      _firestore.collection('purchasedPackages');

  CollectionReference<Map<String, dynamic>> get _txRef =>
      _firestore.collection('transactions');

  Stream<List<PackageModel>> streamPackages({bool activeOnly = false}) {
    return _packagesRef.snapshots().map((snap) {
      final list = snap.docs
          .map(PackageModel.fromDocument)
          .where((p) => !activeOnly || p.active)
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<PurchasedPackageModel>> streamAllPurchasedPackages() {
    return _purchasedRef.snapshots().map((snap) {
      final list = snap.docs.map(PurchasedPackageModel.fromDocument).toList();
      list.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      return list;
    });
  }

  Stream<List<PurchasedPackageModel>> streamCustomerPurchasedPackages(
    String userId,
  ) {
    if (userId.isEmpty) return Stream.value(const []);
    return _purchasedRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(PurchasedPackageModel.fromDocument).toList();
      list.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      return list;
    });
  }

  Future<RepositoryResult<PackageModel>> savePackage(PackageModel pkg) async {
    try {
      if (pkg.name.trim().isEmpty || pkg.price <= 0 || pkg.validityDays <= 0) {
        return const RepositoryResult.failure(
          'Package name, price, and validity must be valid.',
        );
      }
      if (pkg.id.isEmpty) {
        final docRef = await _packagesRef.add(pkg.toMap(isNew: true));
        await AuditLogRepository.instance.log(
          action: 'CREATE_PACKAGE',
          targetType: 'package',
          targetId: docRef.id,
          details: 'Created package "${pkg.name.trim()}"',
        );
        return RepositoryResult.ok(pkg.copyWith(id: docRef.id));
      } else {
        await _packagesRef.doc(pkg.id).update(pkg.toMap(isNew: false));
        await AuditLogRepository.instance.log(
          action: 'UPDATE_PACKAGE',
          targetType: 'package',
          targetId: pkg.id,
          details: 'Updated package "${pkg.name.trim()}"',
        );
        return RepositoryResult.ok(pkg);
      }
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not save package.');
    } catch (_) {
      return const RepositoryResult.failure('Could not save package.');
    }
  }

  Future<RepositoryResult<void>> deletePackage(PackageModel pkg) async {
    try {
      await _packagesRef.doc(pkg.id).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_PACKAGE',
        targetType: 'package',
        targetId: pkg.id,
        details: 'Deleted package "${pkg.name}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not delete package.');
    } catch (_) {
      return const RepositoryResult.failure('Could not delete package.');
    }
  }

  /// Purchases or sells a package and records a linked transaction.
  Future<RepositoryResult<PurchasedPackageModel>> purchasePackage({
    required String userId,
    required String customerName,
    required String customerEmail,
    required PackageModel package,
    required String paymentMethod,
    required bool markPaidImmediately,
  }) async {
    try {
      final now = DateTime.now();
      final totalCount = package.services.isEmpty ? 1 : package.services.length;
      final payStatus = markPaidImmediately ? 'Paid' : 'Pending';
      final purchase = PurchasedPackageModel(
        id: '',
        userId: userId,
        customerName: customerName,
        customerEmail: customerEmail,
        packageId: package.id,
        packageName: package.name,
        price: package.price,
        purchaseDate: now,
        expiryDate: now.add(Duration(days: package.validityDays)),
        totalServices: totalCount,
        remainingServices: totalCount,
        status: 'Active',
        paymentStatus: payStatus,
        paymentMethod: paymentMethod,
        imageUrl: package.imageUrl,
      );

      final purchaseRef =
          await _purchasedRef.add(purchase.toMap(isNew: true));

      final receipt = 'HEER-${DateTime.now().millisecondsSinceEpoch}';
      await _txRef.add({
        'receiptNumber': receipt,
        'userId': userId,
        'customerName': customerName.trim(),
        'appointmentId': '',
        'purchasedPackageId': purchaseRef.id,
        'itemType': 'package',
        'serviceName': package.name,
        'categoryName': 'Packages & Memberships',
        'method': paymentMethod,
        'amount': package.price,
        'paidAmount': markPaidImmediately ? package.price : 0,
        'status': payStatus,
        'date': Timestamp.fromDate(now),
        'notes': 'Package purchase',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await AuditLogRepository.instance.log(
        action: 'PURCHASE_PACKAGE',
        targetType: 'purchasedPackage',
        targetId: purchaseRef.id,
        details: '${package.name} purchased for $customerName ($payStatus)',
      );

      return RepositoryResult.ok(
        PurchasedPackageModel(
          id: purchaseRef.id,
          userId: userId,
          customerName: customerName,
          customerEmail: customerEmail,
          packageId: package.id,
          packageName: package.name,
          price: package.price,
          purchaseDate: now,
          expiryDate: now.add(Duration(days: package.validityDays)),
          totalServices: totalCount,
          remainingServices: totalCount,
          status: 'Active',
          paymentStatus: payStatus,
          paymentMethod: paymentMethod,
          imageUrl: package.imageUrl,
        ),
      );
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not purchase package.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not purchase package.');
    }
  }

  Future<RepositoryResult<void>> redeemService({
    required PurchasedPackageModel purchase,
    required String serviceName,
    String staffId = '',
    String staffName = '',
  }) async {
    try {
      if (purchase.remainingServices <= 0) {
        return const RepositoryResult.failure('No remaining services left.');
      }
      final nextRemaining = purchase.remainingServices - 1;
      final nextStatus = nextRemaining == 0 ? 'Completed' : 'Active';
      final newEntry = PackageUsageEntry(
        service: serviceName,
        date: DateTime.now(),
        staffId: staffId,
        staffName: staffName,
      );
      final updatedUsage = [...purchase.usage, newEntry];
      await _purchasedRef.doc(purchase.id).update({
        'remainingServices': nextRemaining,
        'status': nextStatus,
        'usage': updatedUsage.map((e) => e.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await AuditLogRepository.instance.log(
        action: 'REDEEM_PACKAGE_SERVICE',
        targetType: 'purchasedPackage',
        targetId: purchase.id,
        details:
            'Redeemed "$serviceName" for ${purchase.customerName} ($nextRemaining remaining)',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not record usage.');
    } catch (_) {
      return const RepositoryResult.failure('Could not record usage.');
    }
  }

  Future<RepositoryResult<void>> extendValidity(
    PurchasedPackageModel purchase, {
    int days = 7,
  }) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final base =
          purchase.currentStatus == 'Expired' ? today : purchase.expiryDate;
      final nextExpiry = base.add(Duration(days: days));
      await _purchasedRef.doc(purchase.id).update({
        'expiryDate': Timestamp.fromDate(nextExpiry),
        'status': 'Active',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await AuditLogRepository.instance.log(
        action: 'EXTEND_PACKAGE',
        targetType: 'purchasedPackage',
        targetId: purchase.id,
        details: 'Extended ${purchase.packageName} by $days days',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not extend package.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not extend package.');
    }
  }

  Future<RepositoryResult<void>> cancelPurchasedPackage(
    PurchasedPackageModel purchase,
  ) async {
    try {
      await _purchasedRef.doc(purchase.id).update({
        'status': 'Cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await AuditLogRepository.instance.log(
        action: 'CANCEL_PACKAGE',
        targetType: 'purchasedPackage',
        targetId: purchase.id,
        details: 'Cancelled ${purchase.packageName} for ${purchase.customerName}',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not cancel package.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not cancel package.');
    }
  }
}
