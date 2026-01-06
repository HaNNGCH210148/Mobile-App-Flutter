import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hike.dart';
import '../repository/hike_repository.dart';

class HikeFormView extends StatefulWidget {
  final Hike? hike;
  final String? prefilledLocation;

  const HikeFormView({Key? key, this.hike, this.prefilledLocation})
      : super(key: key);

  @override
  State<HikeFormView> createState() => _HikeFormViewState();
}

class _HikeFormViewState extends State<HikeFormView> {
  final _formKey = GlobalKey<FormState>();
  final HikeRepository _hikeRepository = HikeRepository();

  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _lengthController;
  late TextEditingController _descriptionController;

  String? _selectedDate;
  bool _parking = false;
  String? _selectedDifficulty = 'Easy';

  final List<String> difficulties = ['Easy', 'Medium', 'Hard'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hike?.name ?? '');
    _locationController = TextEditingController(
        text: widget.prefilledLocation ?? widget.hike?.location ?? '');
    _lengthController =
        TextEditingController(text: widget.hike?.length.toString() ?? '');
    _descriptionController =
        TextEditingController(text: widget.hike?.description ?? '');
    _selectedDate = widget.hike?.date;
    _parking = widget.hike?.parking ?? false;
    _selectedDifficulty = widget.hike?.difficulty ?? 'Easy';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _lengthController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
      _selectedDate != null ? DateTime.parse(_selectedDate!) : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _saveHike() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date')),
        );
        return;
      }

      final hike = Hike(
        id: widget.hike?.id,
        name: _nameController.text,
        location: _locationController.text,
        date: _selectedDate!,
        parking: _parking,
        length: double.parse(_lengthController.text),
        difficulty: _selectedDifficulty!,
        description:
        _descriptionController.text.isEmpty ? null : _descriptionController.text,
      );

      if (widget.hike == null) {
        await _hikeRepository.insertHike(hike);
      } else {
        await _hikeRepository.updateHike(hike);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hike saved successfully!'),
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.hike == null ? 'Add Hike' : 'Edit Hike'),
        centerTitle: true,
        backgroundColor: Colors.cyan.shade600,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                controller: _nameController,
                label: 'Name of Hike *',
                icon: Icons.landscape,
                validator: (v) =>
                v == null || v.isEmpty ? 'Please enter a hike name' : null,
              ),
              const SizedBox(height: 16),
              _buildDateTile(),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _locationController,
                label: 'Location *',
                icon: Icons.place,
                validator: (v) =>
                v == null || v.isEmpty ? 'Please enter a location' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _lengthController,
                label: 'Length (km) *',
                icon: Icons.straighten,
                inputType:
                const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter length';
                  final value = double.tryParse(v);
                  if (value == null || value <= 0) {
                    return 'Length must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedDifficulty,
                items: difficulties
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: InputDecoration(
                  labelText: 'Difficulty Level *',
                  prefixIcon: const Icon(Icons.trending_up),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) {
                  setState(() => _selectedDifficulty = value);
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Parking Available'),
                value: _parking,
                onChanged: (v) => setState(() => _parking = v),
                secondary: const Icon(Icons.local_parking),
                activeColor: Colors.cyan,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _descriptionController,
                label: 'Description (Optional)',
                icon: Icons.notes,
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                      icon: const Icon(Icons.cancel),
                      label: const Text('Cancel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade500,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveHike,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Save Hike'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType inputType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.cyan.shade600),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: validator,
    );
  }

  Widget _buildDateTile() {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('Date of Hike *'),
      subtitle: Text(_selectedDate ?? 'No date selected'),
      trailing: const Icon(Icons.calendar_today),
      onTap: _selectDate,
    );
  }
}
