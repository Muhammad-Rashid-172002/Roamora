import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/trips_repository.dart';

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _destination = TextEditingController();
  final _country = TextEditingController();
  final _budget = TextEditingController();
  final _repository = TripsRepository();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _saving = false;

  @override
  void dispose() {
    _destination.dispose();
    _country.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool start) async {
    final initial = start
        ? (_startDate ?? DateTime.now().add(const Duration(days: 1)))
        : (_endDate ??
            _startDate?.add(const Duration(days: 3)) ??
            DateTime.now().add(const Duration(days: 4)));

    final value = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (value == null || !mounted) return;

    setState(() {
      if (start) {
        _startDate = value;
        if (_endDate != null && _endDate!.isBefore(value)) {
          _endDate = null;
        }
      } else {
        _endDate = value;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;

    if (_destination.text.trim().isEmpty ||
        _country.text.trim().isEmpty ||
        _startDate == null ||
        _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete destination and trip dates.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final id = await _repository.createTrip(
        destination: _destination.text,
        country: _country.text,
        startDate: _startDate!,
        endDate: _endDate!,
        budget: num.tryParse(_budget.text.trim()),
      );

      if (!mounted) return;
      Navigator.pop(context, id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not create the trip.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Create a trip',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          TextField(
            controller: _destination,
            decoration: const InputDecoration(
              labelText: 'Destination city',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _country,
            decoration: const InputDecoration(
              labelText: 'Country',
              prefixIcon: Icon(Icons.public_rounded),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _DateButton(
                  label: 'Arrival',
                  value: _startDate,
                  onTap: () => _pickDate(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateButton(
                  label: 'Departure',
                  value: _endDate,
                  onTap: () => _pickDate(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _budget,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Approx. budget (optional)',
              prefixIcon: Icon(Icons.payments_outlined),
              suffixText: 'USD',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.3,
                    ),
                  )
                : const Text('Create trip'),
          ),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value == null
                    ? 'Choose date'
                    : '${value!.day}/${value!.month}/${value!.year}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
