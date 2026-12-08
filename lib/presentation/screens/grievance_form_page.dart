import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../data/models/client_model.dart';
import '../../data/repositories/grievance_repository.dart';
import '../../logic/dashboard/dashboard_bloc.dart';
import '../../logic/dashboard/dashboard_state.dart';
import '../../logic/grievance_form/grievance_form_bloc.dart';
import '../../logic/grievance_form/grievance_form_event.dart';
import '../../logic/grievance_form/grievance_form_state.dart';
import '../../logic/sync/sync_bloc.dart';

class GrievanceFormPage extends StatelessWidget {
  const GrievanceFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => GrievanceFormBloc(ctx.read<GrievanceRepository>()),
      child: Scaffold(
        appBar: AppBar(title: const Text('New Grievance')),
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state.status == DashboardStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.clients.isEmpty) {
              return const Center(child: Text('No clients available'));
            }
            return _GrievanceForm(clients: state.clients);
          },
        ),
      ),
    );
  }
}

class _GrievanceForm extends StatefulWidget {
  final List<Client> clients;
  const _GrievanceForm({required this.clients});

  @override
  State<_GrievanceForm> createState() => _GrievanceFormState();
}

class _GrievanceFormState extends State<_GrievanceForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _notesController = TextEditingController();

  Client? _client;
  String? _ward;
  String? _category;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 70);
    if (file != null && mounted) {
      context.read<GrievanceFormBloc>().add(GrievancePhotoSelected(file.path));
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<GrievanceFormBloc>().add(GrievanceSubmitted(
          name: _nameController.text,
          mobile: _mobileController.text,
          clientId: _client!.id,
          clientName: _client!.name,
          ward: _ward!,
          category: _category!,
          notes: _notesController.text,
        ));
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _nameController.clear();
    _mobileController.clear();
    _notesController.clear();
    setState(() {
      _client = null;
      _ward = null;
      _category = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GrievanceFormBloc, GrievanceFormState>(
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved on device. It will sync when online.')),
          );
          context.read<SyncBloc>().add(SyncRefreshed());
          _resetForm();
        } else if (state.status == FormStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save. Please try again.')),
          );
        }
      },
      builder: (context, state) {
        final saving = state.status == FormStatus.saving;
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Citizen Name',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.name,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixText: '+91 ',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.mobile,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Client>(
                value: _client,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Client',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in widget.clients)
                    DropdownMenuItem(value: c, child: Text('${c.name} - ${c.constituency}')),
                ],
                onChanged: (c) => setState(() {
                  _client = c;
                  _ward = null; // ward list depends on client
                }),
                validator: (v) => Validators.required(v?.id, 'a client'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(_client?.id), // rebuild when client changes
                value: _ward,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Ward',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final w in _client?.wards ?? <Ward>[])
                    DropdownMenuItem(value: w.name, child: Text(w.name)),
                ],
                onChanged: (w) => setState(() => _ward = w),
                validator: (v) => Validators.required(v, 'a ward'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Issue Category',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in AppConstants.categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (c) => setState(() => _category = c),
                validator: (v) => Validators.required(v, 'a category'),
              ),
              const SizedBox(height: 16),
              Text('Sentiment', style: Theme.of(context).textTheme.titleSmall),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in AppConstants.sentiments)
                    ChoiceChip(
                      label: Text(s),
                      selected: state.sentiment == s,
                      onSelected: (_) => context
                          .read<GrievanceFormBloc>()
                          .add(GrievanceSentimentChanged(s)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.photoPath != null)
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(state.photoPath!),
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton.filled(
                      icon: const Icon(Icons.close),
                      onPressed: () =>
                          context.read<GrievanceFormBloc>().add(GrievancePhotoRemoved()),
                    ),
                  ],
                )
              else
                OutlinedButton.icon(
                  onPressed: _showPhotoOptions,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Attach Photo (optional)'),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 250,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: saving ? null : _submit,
                child: saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Grievance'),
              ),
            ],
          ),
        );
      },
    );
  }
}
