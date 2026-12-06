import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/purchase.dart';
import '../../core/theme/app_colors.dart';

import 'package:image_picker/image_picker.dart';

import '../../core/repositories/auth_repository.dart';
import '../../core/repositories/purchase_repository.dart';
import '../../core/repositories/storage_repository.dart';
import '../upload/upload_cubit.dart';
import 'bloc/create_purchase_bloc.dart';
import 'bloc/update_purchase_bloc.dart';

/// Create (initial == null) or Update an existing purchase.
/// Provides [CreatePurchaseBloc] / [UpdatePurchaseBloc] for this screen.
class PurchaseFormScreen extends StatelessWidget {
  const PurchaseFormScreen({super.key, this.initial});

  final Purchase? initial;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<PurchaseRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CreatePurchaseBloc(repository)),
        BlocProvider(create: (_) => UpdatePurchaseBloc(repository)),
        BlocProvider(
          create: (_) => UploadCubit(
            context.read<StorageRepository>(),
            folder: StorageFolder.receipts,
            ownerId: context.read<AuthRepository>().currentUser?.id ?? 'anon',
          ),
        ),
      ],
      child: _PurchaseForm(initial: initial),
    );
  }
}

class _PurchaseForm extends StatefulWidget {
  const _PurchaseForm({this.initial});

  final Purchase? initial;

  @override
  State<_PurchaseForm> createState() => _PurchaseFormState();
}

class _PurchaseFormState extends State<_PurchaseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _store = TextEditingController(text: widget.initial?.store);
  late final _price = TextEditingController(
    text: widget.initial?.price.toStringAsFixed(2),
  );
  late final _customMonths = TextEditingController(
    text: widget.initial?.warrantyMonths.toString(),
  );

  // Ephemeral form state — kept in the widget until "Save".
  late DateTime _date = widget.initial?.purchaseDate ?? DateTime.now();
  late int? _months = _presetFor(widget.initial?.warrantyMonths ?? 12);
  late PurchaseCategory _category =
      widget.initial?.category ?? PurchaseCategory.electronics;

  /// Receipt photo URL (Supabase Storage); changes after a successful upload.
  late String? _receiptUrl = widget.initial?.receiptUrl;

  static const _presets = [12, 24, 36];

  bool get _isEdit => widget.initial != null;

  /// null means "Custom" duration.
  static int? _presetFor(int months) =>
      _presets.contains(months) ? months : null;

  @override
  void dispose() {
    _name.dispose();
    _store.dispose();
    _price.dispose();
    _customMonths.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final months = _months ?? int.parse(_customMonths.text.trim());
    final data = Purchase(
      id: widget.initial?.id ?? '',
      name: _name.text.trim(),
      store: _store.text.trim(),
      purchaseDate: _date,
      warrantyMonths: months,
      category: _category,
      price: double.tryParse(_price.text.replaceAll(',', '.')) ?? 0,
      receiptUrl: _receiptUrl,
    );
    if (_isEdit) {
      context.read<UpdatePurchaseBloc>().add(UpdatePurchaseSubmitted(data));
    } else {
      context.read<CreatePurchaseBloc>().add(CreatePurchaseSubmitted(data));
    }
  }

  void _onDone() => Navigator.of(context).pop();

  void _onError(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: AppColors.red),
  );

  @override
  Widget build(BuildContext context) {
    final isUploading = context.watch<UploadCubit>().state is UploadInProgress;
    final isSaving =
        isUploading ||
        context.watch<CreatePurchaseBloc>().state is PurchaseCreatingState ||
        context.watch<UpdatePurchaseBloc>().state is PurchaseUpdatingState;
    return MultiBlocListener(
      listeners: [
        BlocListener<UploadCubit, UploadState>(
          listener: (_, state) => switch (state) {
            UploadSuccess(:final url) => setState(() => _receiptUrl = url),
            UploadFailure(:final message) => _onError(message),
            _ => null,
          },
        ),
        BlocListener<CreatePurchaseBloc, CreatePurchaseState>(
          listener: (_, state) => switch (state) {
            PurchaseCreateSuccessState() => _onDone(),
            PurchaseCreateErrorState(:final message) => _onError(message),
            _ => null,
          },
        ),
        BlocListener<UpdatePurchaseBloc, UpdatePurchaseState>(
          listener: (_, state) => switch (state) {
            PurchaseUpdateSuccessState() => _onDone(),
            PurchaseUpdateErrorState(:final message) => _onError(message),
            _ => null,
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          leadingWidth: 80,
          leading: TextButton(
            onPressed: isSaving ? null : () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(fontSize: 16)),
          ),
          centerTitle: true,
          title: Text(
            _isEdit ? 'Edit Item' : 'New Item',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          actions: [
            isSaving
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: _save,
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              const _Label('ITEM INFORMATION'),
              _Group(
                children: [
                  _field(
                    'Item Name',
                    _name,
                    'e.g. MacBook Pro 14"',
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Enter at least 2 characters'
                        : null,
                  ),
                  _field(
                    'Store',
                    _store,
                    'e.g. Apple Store',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter store name'
                        : null,
                  ),
                  _field(
                    'Price',
                    _price,
                    '0.00',
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final value = double.tryParse(
                        (v ?? '').replaceAll(',', '.'),
                      );
                      return value == null || value < 0
                          ? 'Enter a valid price'
                          : null;
                    },
                  ),
                  _row(
                    'Category',
                    DropdownButtonHideUnderline(
                      child: DropdownButton<PurchaseCategory>(
                        value: _category,
                        items: [
                          for (final c in PurchaseCategory.values)
                            DropdownMenuItem(value: c, child: Text(c.label)),
                        ],
                        onChanged: (c) => setState(() => _category = c!),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Label('PURCHASE DATE'),
              _Group(
                children: [
                  SizedBox(
                    height: 160,
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: _date,
                      maximumDate: DateTime.now().add(const Duration(days: 1)),
                      onDateTimeChanged: (d) => _date = d,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Label('WARRANTY'),
              _Group(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Warranty Duration',
                          style: TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final m in [..._presets, null])
                              ChoiceChip(
                                label: Text(
                                  m == null
                                      ? 'Custom'
                                      : '${m ~/ 12} Year${m > 12 ? 's' : ''}',
                                ),
                                selected: _months == m,
                                showCheckmark: false,
                                selectedColor: AppColors.blue,
                                labelStyle: TextStyle(
                                  color: _months == m
                                      ? Colors.white
                                      : AppColors.text,
                                ),
                                onSelected: (_) => setState(() => _months = m),
                              ),
                          ],
                        ),
                        if (_months == null)
                          TextFormField(
                            controller: _customMonths,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Months',
                            ),
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              return n == null || n < 1 || n > 240
                                  ? 'Enter 1–240 months'
                                  : null;
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _Label('RECEIPT'),
              _ReceiptPicker(
                url: _receiptUrl,
                isUploading: isUploading,
                onRemove: () => setState(() => _receiptUrl = null),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String hint, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
  }) => _row(
    label,
    Expanded(
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        textAlign: TextAlign.right,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.secondary),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    ),
  );

  Widget _row(String label, Widget trailing) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: const TextStyle(fontSize: 15)),
        ),
        if (trailing is Expanded) trailing else ...[const Spacer(), trailing],
      ],
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.secondary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.separator),
            children[i],
          ],
        ],
      ),
    ),
  );
}

/// Receipt photo area: preview, upload progress, pick from gallery/camera.
class _ReceiptPicker extends StatelessWidget {
  const _ReceiptPicker({
    required this.url,
    required this.isUploading,
    required this.onRemove,
  });

  final String? url;
  final bool isUploading;
  final VoidCallback onRemove;

  void _choose(BuildContext context) {
    final cubit = context.read<UploadCubit>();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(sheet);
                cubit.pickAndUpload(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(sheet);
                cubit.pickAndUpload(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (isUploading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (url != null) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          Image.network(url!, fit: BoxFit.cover),
          Positioned(
            top: 6,
            right: 6,
            child: IconButton.filledTonal(
              icon: const Icon(Icons.close, size: 18),
              onPressed: onRemove,
            ),
          ),
        ],
      );
    } else {
      content = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFE6F0FF),
            child: Icon(Icons.photo_camera, color: AppColors.blue),
          ),
          SizedBox(height: 8),
          Text('Upload Receipt Photo'),
        ],
      );
    }
    return Container(
      height: url == null ? 110 : 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: InkWell(
        onTap: isUploading ? null : () => _choose(context),
        child: content,
      ),
    );
  }
}
