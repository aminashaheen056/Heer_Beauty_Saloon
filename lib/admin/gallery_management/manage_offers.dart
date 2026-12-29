import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../services/offer_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class ManageOffersScreen extends StatefulWidget {
  const ManageOffersScreen({super.key});

  @override
  State<ManageOffersScreen> createState() => _ManageOffersScreenState();
}

class _ManageOffersScreenState extends State<ManageOffersScreen> {
  Future<void> _openForm({OfferItemModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController(text: existing?.title ?? '');
    final discount = TextEditingController(
      text: existing == null ? '' : '${existing.discountPercent}',
    );
    final desc = TextEditingController(text: existing?.description ?? '');
    DateTime validUntil = existing?.validUntil ??
        HeerFormatters.today().add(const Duration(days: 30));
    String image = existing?.imageUrl ?? AdminAssets.images.first;

    final ok = await AdminUi.formDialog(
      context,
      title: existing == null ? 'Add Offer' : 'Edit Offer',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          AdminUi.field(
            title,
            'Offer title',
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            discount,
            'Discount (%)',
            keyboardType: TextInputType.number,
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              if (n == null || n < 1 || n > 100) return 'Enter 1 to 100';
              return null;
            },
          ),
          AdminUi.field(
            desc,
            'Description',
            maxLines: 3,
            validator: AdminUi.validateRequired,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  final d = await AdminUi.pickDate(
                    context,
                    validUntil,
                    first: HeerFormatters.today(),
                  );
                  if (d != null) setState(() => validUntil = d);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.mocha,
                  side: const BorderSide(color: AdminColors.golden),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text('Valid until ${HeerFormatters.longDate(validUntil)}'),
              ),
            ),
          ),
          AdminImagePicker(
            value: image,
            storageFolder: 'offers',
            onChanged: (v) => setState(() => image = v),
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await OfferRepository.instance.saveOffer(
      OfferItemModel(
        id: existing?.id ?? '',
        title: title.text.trim(),
        discountPercent: int.parse(discount.text.trim()),
        description: desc.text.trim(),
        validUntil: validUntil,
        imageUrl: image,
        active: existing?.active ?? true,
      ),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (existing == null ? 'Offer created' : 'Offer updated')
          : (res.errorMessage ?? 'Could not save offer'),
      isError: !res.success,
    );
  }

  Future<void> _delete(OfferItemModel o) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete offer?',
      message: '"${o.title}" will be removed.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    await OfferRepository.instance.deleteOffer(o);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Offers & Discounts'),
      floatingActionButton: AdminUi.fab(
        'Add Offer',
        Icons.add,
        () => _openForm(),
      ),
      body: StreamBuilder<List<OfferItemModel>>(
        stream: OfferRepository.instance.streamOffers(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }
          final list = snap.data ?? const [];
          if (list.isEmpty) {
            return AdminUi.emptyState(
              'No offers or discounts added yet.',
              icon: Icons.local_offer_outlined,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final o = list[i];
              return AdminUi.card(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Opacity(
                            opacity: o.active && !o.expired ? 1 : 0.5,
                            child: HeerImage(
                              o.imageUrl,
                              height: 130,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AdminColors.blushPink,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${o.discountPercent}% OFF',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (o.expired)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: AdminUi.statusChip('Expired'),
                          ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            o.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AdminColors.mocha,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            o.description,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AdminColors.mocha.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Valid until ${HeerFormatters.longDate(o.validUntil)}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AdminColors.golden,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Switch(
                                value: o.active,
                                activeTrackColor: AdminColors.blushPink,
                                onChanged: (v) => OfferRepository.instance
                                    .toggleActive(o.id, v),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AdminColors.mocha,
                                ),
                                onPressed: () => _openForm(existing: o),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AdminColors.red,
                                ),
                                onPressed: () => _delete(o),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
