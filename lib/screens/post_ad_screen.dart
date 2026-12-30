import 'package:flutter/material.dart';
import 'package:zanzisoko/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/zanzibar_locations.dart';
import '../models/listing.dart';
import '../providers/app_providers.dart';
import '../services/image_service.dart';

class PostAdScreen extends ConsumerStatefulWidget {
  const PostAdScreen({super.key});

  @override
  ConsumerState<PostAdScreen> createState() => _PostAdScreenState();
}

class _PostAdScreenState extends ConsumerState<PostAdScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(
      text: ref.read(authProvider)?.phoneNumber ?? '',
    );
  }

  Currency _currency = Currency.tzs;
  ListingCategory _category = ListingCategory.electronics;
  ItemCondition _condition = ItemCondition.used;
  ZanzibarIsland _island = ZanzibarIsland.unguja;
  String _district = ZanzibarLocations.districtsByIsland[ZanzibarIsland.unguja]!.first;
  List<String> _imagePaths = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final paths = await ImageService.pickAndCompressImages(maxImages: 5);
    if (paths.isNotEmpty) {
      setState(() => _imagePaths = paths);
    }
  }

  void _submit(AppLocalizations l10n) {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.signInSubtitle)),
      );
      return;
    }

    ref.read(listingsProvider.notifier).addListing(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          currency: _currency,
          category: _category,
          condition: _condition,
          island: _island,
          district: _district,
          seller: user,
          phone: _phoneController.text.trim(),
          imageUrls: _imagePaths,
        );

    _titleController.clear();
    _descController.clear();
    _priceController.clear();
    setState(() => _imagePaths = []);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adPublished)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final districts = ZanzibarLocations.districtsFor(_island);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.postAdTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(
                _imagePaths.isEmpty
                    ? l10n.addPhotos
                    : '${_imagePaths.length} / 5',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.itemTitleLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.itemTitleLabel : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.descriptionLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.descriptionLabel : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.priceLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v ?? '');
                      if (parsed == null || parsed <= 0) return l10n.priceLabel;
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<Currency>(
                    value: _currency,
                    decoration: InputDecoration(
                      labelText: l10n.currencyLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: Currency.tzs, child: Text('TZS')),
                      DropdownMenuItem(value: Currency.usd, child: Text('USD')),
                    ],
                    onChanged: (v) => setState(() => _currency = v ?? Currency.tzs),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ListingCategory>(
              value: _category,
              decoration: InputDecoration(
                labelText: l10n.categoryLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: ListingCategory.properties,
                  child: Text(l10n.categoryProperties),
                ),
                DropdownMenuItem(
                  value: ListingCategory.electronics,
                  child: Text(l10n.categoryElectronics),
                ),
                DropdownMenuItem(
                  value: ListingCategory.vehicles,
                  child: Text(l10n.categoryVehicles),
                ),
                DropdownMenuItem(
                  value: ListingCategory.furniture,
                  child: Text(l10n.categoryFurniture),
                ),
                DropdownMenuItem(
                  value: ListingCategory.fashion,
                  child: Text(l10n.categoryFashion),
                ),
                DropdownMenuItem(
                  value: ListingCategory.other,
                  child: Text(l10n.categoryOther),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            SegmentedButton<ItemCondition>(
              segments: [
                ButtonSegment(
                  value: ItemCondition.brandNew,
                  label: Text(l10n.conditionNew),
                ),
                ButtonSegment(
                  value: ItemCondition.used,
                  label: Text(l10n.conditionUsed),
                ),
              ],
              selected: {_condition},
              onSelectionChanged: (s) => setState(() => _condition = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ZanzibarIsland>(
                    value: _island,
                    decoration: InputDecoration(
                      labelText: l10n.islandLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: ZanzibarIsland.unguja,
                        child: Text(l10n.unguja),
                      ),
                      DropdownMenuItem(
                        value: ZanzibarIsland.pemba,
                        child: Text(l10n.pemba),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _island = v;
                          _district = ZanzibarLocations.districtsFor(v).first;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _district,
                    decoration: InputDecoration(
                      labelText: l10n.districtLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: districts
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _district = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phoneLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.phoneLabel : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => _submit(l10n),
              child: Text(l10n.publishAd),
            ),
          ],
        ),
      ),
    );
  }
}
