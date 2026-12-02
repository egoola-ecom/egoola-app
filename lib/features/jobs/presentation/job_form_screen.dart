import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/district_thana_fields.dart';
import '../../../core/widgets/form_field_label.dart';
import '../../catalog/data/catalog_providers.dart';
import '../data/job_providers.dart';
import '../data/job_repository.dart';
import '../domain/job.dart';
import 'widgets/budget_builder.dart';
import 'widgets/service_category_picker.dart';

/// Post a job, or (with [jobId]) edit one that has not been hired yet. The
/// budget builder works in "reconcile" mode on edit: saved options are
/// changed in place, new rows are added, nothing is removed.
class JobFormScreen extends ConsumerStatefulWidget {
  const JobFormScreen({super.key, this.jobId});

  final int? jobId;

  @override
  ConsumerState<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends ConsumerState<JobFormScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _titleBn = TextEditingController();
  final _descriptionBn = TextEditingController();
  final _includes = TextEditingController();
  final _days = TextEditingController();
  BudgetController _budget = BudgetController();

  Job? _job;
  int? _category;
  bool _urgent = false;
  DateTime? _from;
  DateTime? _to;
  String? _district;
  String? _thana;
  bool _loading = false;
  bool _saving = false;
  String? _loadError;
  String? _banner;
  String? _budgetError;
  Map<String, String> _errors = const {};

  bool get _editing => widget.jobId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      _loading = true;
      _load();
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _titleBn, _descriptionBn, _includes, _days]) {
      c.dispose();
    }
    _budget.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final job = await ref.read(jobRepositoryProvider).fetchJob(widget.jobId!);
      String? district;
      String? thana;
      if (job.cityId != null) {
        final districts = await ref.read(districtPlacesProvider.future);
        final city = districts.where((d) => d.id == job.cityId).firstOrNull;
        district = city?.name;
        if (city != null && job.thanaId != null) {
          final thanas = await ref.read(thanaPlacesProvider(city.id).future);
          thana = thanas.where((t) => t.id == job.thanaId).firstOrNull?.name;
        }
      }
      if (!mounted) return;
      setState(() {
        _job = job;
        _category = job.categoryId;
        _title.text = job.title;
        _description.text = job.description;
        _titleBn.text = job.titleBn ?? '';
        _descriptionBn.text = job.descriptionBn ?? '';
        _includes.text = job.packageIncludes ?? '';
        _days.text = job.deliveryDays?.toString() ?? '';
        _urgent = job.urgent;
        _from = job.availableFrom;
        _to = job.availableTo;
        _district = district;
        _thana = thana;
        _budget.dispose();
        _budget = BudgetController(job.tiers);
        _loading = false;
      });
    } on JobException catch (e) {
      if (mounted) setState(() => _loadError = e.text);
    } catch (_) {
      if (mounted) setState(() => _loadError = 'Could not load this job.');
    }
  }

  Future<void> _pickDate(bool from) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ? _from : _to) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => from ? _from = picked : _to = picked);
  }

  /// An optional text goes only when filled, or when it was saved before and
  /// is now cleared (so the buyer can empty it).
  Map<String, dynamic> _optional(String key, TextEditingController c, String? saved) {
    final text = c.text.trim();
    return (text.isNotEmpty || (saved != null && saved.isNotEmpty)) ? {key: text} : {};
  }

  String? _date(DateTime? d) => d == null ? null : DateFormat('yyyy-MM-dd').format(d);

  Future<void> _submit() async {
    setState(() {
      _banner = null;
      _errors = const {};
      _budgetError = null;
    });
    final problems = <String, String>{};
    if (_category == null && !_editing) problems['category'] = 'Choose a service category.';
    if (_title.text.trim().isEmpty) problems['title'] = 'Enter a title.';
    if (_description.text.trim().isEmpty) problems['description'] = 'Describe the work.';
    if (problems.isNotEmpty) {
      setState(() => _errors = problems);
      return;
    }
    final dup = _budget.duplicateType;
    if (dup != null) {
      setState(() => _budgetError = 'Two budget options use the same price type (${priceTypeLabel(dup)}). Use one row per type.');
      return;
    }
    final items = _budget.items();
    if (!_editing && items.isEmpty) {
      setState(() => _budgetError = 'A job needs at least one budget option.');
      return;
    }

    setState(() => _saving = true);
    try {
      final districts = await ref.read(districtPlacesProvider.future);
      final city = _district == null ? null : districts.where((d) => d.name == _district).firstOrNull;
      int? thanaId;
      if (city != null && _thana != null) {
        final thanas = await ref.read(thanaPlacesProvider(city.id).future);
        thanaId = thanas.where((t) => t.name == _thana).firstOrNull?.id;
      }
      final job = _job;
      final body = <String, dynamic>{
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        ..._optional('title_bn', _titleBn, job?.titleBn),
        ..._optional('description_bn', _descriptionBn, job?.descriptionBn),
        ..._optional('package_includes', _includes, job?.packageIncludes),
        'urgent': _urgent,
        'delivery_days': int.tryParse(_days.text.trim()),
        'available_from': _date(_from),
        'available_to': _date(_to),
        'country': city?.countryId,
        'state': city?.stateId,
        'city': city?.id,
        'thana': thanaId,
        if (items.isNotEmpty) 'skus': items,
        if (_category != null && _category != job?.categoryId) 'category': _category,
      };
      final repo = ref.read(jobRepositoryProvider);
      final saved = _editing ? await repo.update(widget.jobId!, body) : await repo.create(body);
      ref.invalidate(jobFeedProvider);
      ref.invalidate(jobDetailProvider(saved.id));
      if (!mounted) return;
      if (_editing) {
        context.pop();
      } else {
        context.pushReplacement('/jobs/${saved.id}');
      }
    } on JobException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors = e.fields;
        _budgetError = e.fields['skus'];
        _banner = e.message ?? (e.fields.isNotEmpty ? 'Please fix the highlighted fields and try again.' : null);
        _saving = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _banner = 'Something went wrong. Please try again.';
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationError = [_errors['country'], _errors['state'], _errors['city'], _errors['thana']].whereType<String>().join('\n');

    Widget body;
    if (_loadError != null) {
      body = Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_loadError!, textAlign: TextAlign.center)));
    } else if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_job != null && !_job!.status.canEdit) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _job!.status == JobStatus.inProgress
                ? 'This job has been hired. Only an admin can change it now; you can still mark it complete.'
                : "This job can no longer be edited (it's completed or cancelled).",
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_banner != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFEF3F2), borderRadius: BorderRadius.circular(8)),
                child: Text(_banner!, style: const TextStyle(color: Color(0xFFB42318))),
              ),
            const FormFieldLabel('Category (service)', required: true),
            ServiceCategoryPicker(currentName: _job?.categoryName, error: _errors['category'], onChanged: (id) => _category = id),
            const SizedBox(height: 16),
            const FormFieldLabel('Title', required: true),
            TextField(controller: _title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(errorText: _errors['title'])),
            const SizedBox(height: 16),
            const FormFieldLabel('Description', required: true),
            TextField(controller: _description, maxLines: 4, decoration: InputDecoration(errorText: _errors['description'])),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text('Add Bangla text (optional)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              children: [
                TextField(controller: _titleBn, decoration: InputDecoration(labelText: 'Title (Bangla)', errorText: _errors['title_bn'])),
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionBn,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: 'Description (Bangla)', errorText: _errors['description_bn']),
                ),
                const SizedBox(height: 8),
              ],
            ),
            const SizedBox(height: 8),
            const FormFieldLabel('What the work includes (optional)'),
            TextField(controller: _includes, maxLines: 2, decoration: InputDecoration(errorText: _errors['package_includes'])),
            const SizedBox(height: 16),
            const FormFieldLabel('Needed within (days)'),
            TextField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(errorText: _errors['delivery_days']),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('This job is urgent'),
              value: _urgent,
              onChanged: (v) => setState(() => _urgent = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _dateButton('Available from', _from, () => _pickDate(true), () => setState(() => _from = null))),
                const SizedBox(width: 10),
                Expanded(child: _dateButton('Available to', _to, () => _pickDate(false), () => setState(() => _to = null))),
              ],
            ),
            if (_errors['available_from'] != null || _errors['available_to'] != null)
              Text([_errors['available_from'], _errors['available_to']].whereType<String>().join('\n'), style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
            const SizedBox(height: 16),
            DistrictThanaFields(
              required: false,
              district: _district,
              thana: _thana,
              onDistrictChanged: (v) => setState(() {
                _district = v;
                _thana = null;
              }),
              onThanaChanged: (v) => setState(() => _thana = v),
            ),
            if (locationError.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(locationError, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12))),
            const SizedBox(height: 20),
            const FormFieldLabel('Your budget', required: true),
            BudgetBuilder(controller: _budget, error: _budgetError),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Saving…' : (_editing ? 'Save changes' : 'Post job')),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: Text(_editing ? 'Edit job' : 'Post a job', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: body,
    );
  }

  Widget _dateButton(String label, DateTime? value, VoidCallback onPick, VoidCallback onClear) {
    return OutlinedButton(
      onPressed: onPick,
      onLongPress: onClear,
      child: Text(value == null ? '$label (optional)' : '$label: ${DateFormat('dd MMM yyyy').format(value)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
    );
  }
}
