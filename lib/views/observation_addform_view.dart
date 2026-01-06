import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/observation.dart';
import '../repository/obser_repository.dart';

class ObservationFormView extends StatefulWidget {
  final int hikeId;
  final Observation? observation;

  const ObservationFormView({
    Key? key,
    required this.hikeId,
    this.observation,
  }) : super(key: key);

  @override
  State<ObservationFormView> createState() => _ObservationFormViewState();
}

class _ObservationFormViewState extends State<ObservationFormView> {
  final _formKey = GlobalKey<FormState>();
  final ObserRepository _observationRepository = ObserRepository();

  late TextEditingController _observationController;
  late TextEditingController _commentController;
  late String _selectedTime;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _observationController = TextEditingController(
      text: widget.observation?.observation ?? '',
    );
    _commentController = TextEditingController(
      text: widget.observation?.comment ?? '',
    );
    _selectedTime = widget.observation?.time ?? _getCurrentDateTime();
  }

  String _getCurrentDateTime() {
    return DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
  }

  @override
  void dispose() {
    _observationController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_selectedTime.split(' ')[0]),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(DateTime.parse(_selectedTime)),
      );

      if (pickedTime != null) {
        setState(() {
          final dateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _selectedTime = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
        });
      }
    }
  }

  Future<void> _saveObservation() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        if (widget.observation == null) {
          final newObservation = Observation(
            hikeId: widget.hikeId,
            observation: _observationController.text,
            time: _selectedTime,
            comment: _commentController.text.isEmpty ? null : _commentController.text,
          );
          await _observationRepository.insertObservation(newObservation);
        } else {
          final updatedObservation = widget.observation!.copyWith(
            observation: _observationController.text,
            time: _selectedTime,
            comment: _commentController.text.isEmpty ? null : _commentController.text,
          );
          await _observationRepository.updateObservation(updatedObservation);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Observation saved successfully')),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.observation == null ? 'Add Observation' : 'Edit Observation'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Observation
              TextFormField(
                controller: _observationController,
                decoration: InputDecoration(
                  labelText: 'Observation *',
                  border: OutlineInputBorder(),
                  hintText: 'Describe what you observed',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Observation is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Time
              ListTile(
                title: const Text('Time *'),
                subtitle: Text(_selectedTime),
                trailing: const Icon(Icons.date_range),
                onTap: _selectDateTime,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),

              // Comment
              TextFormField(
                controller: _commentController,
                decoration: InputDecoration(
                  labelText: 'Comment',
                  border: OutlineInputBorder(),
                  hintText: 'Additional comments (optional)',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveObservation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
