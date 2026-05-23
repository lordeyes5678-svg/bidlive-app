// lib/presentation/screens/auction/create_auction_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/auction_entity.dart';
import '../../providers/app_providers.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/loading_overlay.dart';

class CreateAuctionScreen extends ConsumerStatefulWidget {
  const CreateAuctionScreen({super.key});

  @override
  ConsumerState<CreateAuctionScreen> createState() => _CreateAuctionScreenState();
}

class _CreateAuctionScreenState extends ConsumerState<CreateAuctionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _startBidCtrl = TextEditingController();
  final _reserveCtrl = TextEditingController();
  final _buyNowCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  String _selectedCategory = AppConstants.categories[1];
  String _selectedCondition = AppConstants.conditions[0];
  DateTime _startTime = DateTime.now().add(const Duration(hours: 1));
  DateTime _endTime = DateTime.now().add(const Duration(days: 3));
  final List<File> _images = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose();
    _startBidCtrl.dispose(); _reserveCtrl.dispose();
    _buyNowCtrl.dispose(); _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_images.length >= AppConstants.maxImagesPerAuction) return;
    final picker = ImagePicker();
    final remaining = AppConstants.maxImagesPerAuction - _images.length;
    final files = await picker.pickMultiImage(limit: remaining);
    setState(() {
      _images.addAll(files.map((f) => File(f.path)));
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one image'),
            backgroundColor: AppTheme.error));
      return;
    }
    setState(() => _isLoading = true);

    final user = ref.read(currentUserProvider).value!;
    final auction = AuctionEntity(
      auctionId: '',
      sellerId: user.uid,
      sellerName: user.name,
      sellerAvatarUrl: user.avatarUrl,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _selectedCategory,
      condition: _conditionFromString(_selectedCondition),
      images: [],
      startingBid: double.parse(_startBidCtrl.text),
      reservePrice: _reserveCtrl.text.isNotEmpty
          ? double.tryParse(_reserveCtrl.text) : null,
      buyItNowPrice: _buyNowCtrl.text.isNotEmpty
          ? double.tryParse(_buyNowCtrl.text) : null,
      currentBid: double.parse(_startBidCtrl.text),
      bidCount: 0,
      startTime: _startTime,
      endTime: _endTime,
      status: _startTime.isBefore(DateTime.now())
          ? AuctionStatus.live : AuctionStatus.scheduled,
      location: _locationCtrl.text.isNotEmpty ? _locationCtrl.text.trim() : null,
      createdAt: DateTime.now(),
    );

    final result = await ref.read(auctionRepositoryProvider)
        .createAuction(auction, _images);

    setState(() => _isLoading = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: AppTheme.error)),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Auction created successfully! 🎉'),
              backgroundColor: AppTheme.success));
        context.pop();
      },
    );
  }

  AuctionCondition _conditionFromString(String s) {
    switch (s) {
      case 'New': return AuctionCondition.newItem;
      case 'Like New': return AuctionCondition.likeNew;
      case 'For Parts': return AuctionCondition.forParts;
      default: return AuctionCondition.used;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        appBar: AppBar(title: const Text('Create Auction')),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Images
                _SectionHeader('Photos', '${_images.length}/${AppConstants.maxImagesPerAuction}'),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 100, height: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppTheme.primaryOrange.withOpacity(0.4),
                                style: BorderStyle.solid),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  color: AppTheme.primaryOrange),
                              SizedBox(height: 4),
                              Text('Add Photo',
                                  style: TextStyle(fontSize: 11,
                                      color: AppTheme.primaryOrange)),
                            ],
                          ),
                        ),
                      ),
                      ..._images.asMap().entries.map((e) => Stack(
                        children: [
                          Container(
                            width: 100, height: 100,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: FileImage(e.value), fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 4, right: 12,
                            child: GestureDetector(
                              onTap: () => setState(() => _images.removeAt(e.key)),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.red, shape: BoxShape.circle),
                                child: const Icon(Icons.close,
                                    color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      )).toList(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                _SectionHeader('Details'),
                const SizedBox(height: 12),
                CustomTextField(controller: _titleCtrl, label: 'Item title',
                    hint: 'What are you selling?',
                    prefixIcon: Icons.title,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                const SizedBox(height: 12),
                CustomTextField(controller: _descCtrl, label: 'Description',
                    hint: 'Describe the item in detail...',
                    prefixIcon: Icons.description_outlined,
                    maxLines: 4,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                const SizedBox(height: 12),

                Row(children: [
                  Expanded(child: _DropdownField(
                    label: 'Category', value: _selectedCategory,
                    items: AppConstants.categories.skip(1).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _DropdownField(
                    label: 'Condition', value: _selectedCondition,
                    items: AppConstants.conditions,
                    onChanged: (v) => setState(() => _selectedCondition = v!),
                  )),
                ]),
                const SizedBox(height: 12),
                CustomTextField(controller: _locationCtrl,
                    label: 'Location (optional)', prefixIcon: Icons.location_on_outlined),
                const SizedBox(height: 24),

                _SectionHeader('Pricing'),
                const SizedBox(height: 12),
                CustomTextField(controller: _startBidCtrl,
                    label: 'Starting bid (\$)', hint: '0',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.attach_money,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (double.tryParse(v) == null) return 'Enter valid amount';
                      return null;
                    }),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: CustomTextField(controller: _reserveCtrl,
                      label: 'Reserve price (\$)', hint: 'Optional',
                      keyboardType: TextInputType.number, prefixIcon: Icons.lock_outline)),
                  const SizedBox(width: 12),
                  Expanded(child: CustomTextField(controller: _buyNowCtrl,
                      label: 'Buy It Now (\$)', hint: 'Optional',
                      keyboardType: TextInputType.number, prefixIcon: Icons.bolt_outlined)),
                ]),
                const SizedBox(height: 24),

                _SectionHeader('Schedule'),
                const SizedBox(height: 12),
                _DateTimeRow(label: 'Start', value: _startTime,
                    onTap: () async {
                      final dt = await _pickDateTime(context, _startTime);
                      if (dt != null) setState(() => _startTime = dt);
                    }),
                const SizedBox(height: 8),
                _DateTimeRow(label: 'End', value: _endTime,
                    onTap: () async {
                      final dt = await _pickDateTime(context, _endTime);
                      if (dt != null) setState(() => _endTime = dt);
                    }),

                const SizedBox(height: 32),
                PrimaryButton(label: 'Publish Auction',
                    onPressed: _submit, isFullWidth: true, icon: Icons.gavel),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _pickDateTime(BuildContext context, DateTime initial) async {
    final date = await showDatePicker(
      context: context, initialDate: initial,
      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return null;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _SectionHeader(this.title, [this.subtitle]);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(width: 8),
          Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final void Function(String?) onChanged;

  const _DropdownField({required this.label, required this.value,
      required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
      onChanged: onChanged,
    );
  }
}

class _DateTimeRow extends StatelessWidget {
  final String label;
  final DateTime value;
  final VoidCallback onTap;

  const _DateTimeRow({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF2A2A2A) : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
            const SizedBox(width: 10),
            Text('$label: ', style: Theme.of(context).textTheme.bodyMedium),
            Text(
              '${value.day}/${value.month}/${value.year} ${value.hour.toString().padLeft(2,'0')}:${value.minute.toString().padLeft(2,'0')}',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
