import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/data/catalog_providers.dart';
import '../data/project_providers.dart';
import '../domain/project.dart';

/// "Post Your Project" — `postService.blade.php`'s real form, rendered in
/// `session('buyer')` mode (Project Title, District, Thana, Category, Start
/// time, End time, Hire For fixed/hourly, Project Description, Urgent).
/// Sub-category and image/video upload are left out — see
/// `description_phase_3.md`'s Known simplifications for why.
class PostProjectScreen extends ConsumerStatefulWidget {
  const PostProjectScreen({super.key});

  @override
  ConsumerState<PostProjectScreen> createState() => _PostProjectScreenState();
}

class _PostProjectScreenState extends ConsumerState<PostProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'Need ');
  final _amountController = TextEditingController();
  final _hoursController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _district;
  String? _thana;
  String? _category;
  DateTime? _startDate;
  DateTime? _endDate;
  ProjectPriceType _priceType = ProjectPriceType.fixed;
  bool _urgent = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _hoursController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 365)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now));
    if (time == null) return;
    final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isStart) {
        _startDate = combined;
      } else {
        _endDate = combined;
      }
    });
  }

  double get _totalAmount {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (_priceType == ProjectPriceType.fixed) return amount;
    final hours = int.tryParse(_hoursController.text) ?? 0;
    return amount * hours;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_district == null || _thana == null || _category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a District, Thana, and Category.')),
      );
      return;
    }
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Start and End time.')),
      );
      return;
    }
    if (!_endDate!.isAfter(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after the start time.')),
      );
      return;
    }

    ref.read(projectsProvider.notifier).post(Project(
          id: 'project_${DateTime.now().microsecondsSinceEpoch}',
          title: _titleController.text.trim(),
          district: _district!,
          thana: _thana!,
          category: _category!,
          startDate: _startDate!,
          endDate: _endDate!,
          priceType: _priceType,
          amount: double.tryParse(_amountController.text) ?? 0,
          hours: _priceType == ProjectPriceType.hourly ? int.tryParse(_hoursController.text) : null,
          description: _descriptionController.text.trim(),
          urgent: _urgent,
          postedAt: DateTime.now(),
          postedByMe: true,
        ));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Service Post Success')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final districtsAsync = ref.watch(districtsProvider);
    final thanas = _district == null ? const <String>[] : ref.watch(thanasProvider(_district!)).value ?? const <String>[];
    final categoriesAsync = ref.watch(projectCategoriesProvider);

    return Scaffold(
      appBar: AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('Post Your Project', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              const _FieldLabel('Project Title', required: true),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: 'Need....'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Project Title is required' : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('District', required: true),
              districtsAsync.when(
                data: (districts) => _Dropdown<String>(
                  hint: 'Select District',
                  value: _district,
                  items: districts,
                  onChanged: (v) => setState(() {
                    _district = v;
                    _thana = null;
                  }),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => const Text('Could not load districts.'),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Thana', required: true),
              _Dropdown<String>(
                hint: 'Select Thana',
                value: _thana,
                items: thanas,
                onChanged: _district == null ? null : (v) => setState(() => _thana = v),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Category', required: true),
              categoriesAsync.when(
                data: (categories) => _Dropdown<String>(
                  hint: 'Select Category',
                  value: _category,
                  items: [for (final c in categories) c.name],
                  onChanged: (v) => setState(() => _category = v),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => const Text('Could not load categories.'),
              ),
              const SizedBox(height: 16),
              _DateField(label: 'Start time', value: _startDate, onTap: () => _pickDate(isStart: true)),
              const SizedBox(height: 16),
              _DateField(label: 'End time', value: _endDate, onTap: () => _pickDate(isStart: false)),
              const SizedBox(height: 16),
              const Text('Hire For', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              RadioGroup<ProjectPriceType>(
                groupValue: _priceType,
                onChanged: (v) => setState(() => _priceType = v!),
                child: const Column(
                  children: [
                    RadioListTile<ProjectPriceType>(contentPadding: EdgeInsets.zero, title: Text('Fixed Price'), value: ProjectPriceType.fixed),
                    RadioListTile<ProjectPriceType>(contentPadding: EdgeInsets.zero, title: Text('Hourly Rate'), value: ProjectPriceType.hourly),
                  ],
                ),
              ),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: _priceType == ProjectPriceType.fixed ? 'Price (BDT)' : 'BDT / hr'),
                validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter a valid amount' : null,
              ),
              if (_priceType == ProjectPriceType.hourly) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _hoursController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Total hour'),
                  validator: (v) => (v == null || int.tryParse(v) == null) ? 'Enter a valid number of hours' : null,
                ),
              ],
              const SizedBox(height: 16),
              InputDecorator(
                decoration: const InputDecoration(labelText: 'Total Amount'),
                child: Text('BDT ${_totalAmount.toStringAsFixed(0)} ৳', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Project Description', helperText: 'Minimum 30 & Maximum 300 Character'),
                validator: (v) {
                  final length = v?.trim().length ?? 0;
                  if (length < 30) return 'Please write at least 30 characters';
                  if (length > 300) return 'Please keep it under 300 characters';
                  return null;
                },
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _urgent,
                onChanged: (v) => setState(() => _urgent = v ?? false),
                title: const Text('Mark as Urgent'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _submit, child: const Text('Post')),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700, fontSize: 13),
          children: [
            if (required) const TextSpan(text: '* ', style: TextStyle(color: Colors.redAccent)),
            TextSpan(text: label),
          ],
        ),
      ),
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({required this.hint, required this.value, required this.items, required this.onChanged});

  final String hint;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      hint: Text(hint, overflow: TextOverflow.ellipsis),
      items: [for (final item in items) DropdownMenuItem(value: item, child: Text('$item', overflow: TextOverflow.ellipsis))],
      onChanged: onChanged,
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onTap});

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = value == null
        ? 'Select date & time'
        : '${value!.year}-${value!.month.toString().padLeft(2, '0')}-${value!.day.toString().padLeft(2, '0')} '
            '${value!.hour.toString().padLeft(2, '0')}:${value!.minute.toString().padLeft(2, '0')}';
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)),
        child: Text(text, style: TextStyle(color: value == null ? Colors.black45 : Colors.black87)),
      ),
    );
  }
}
