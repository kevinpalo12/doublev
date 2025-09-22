import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../cubit/users_cubit.dart';
import '../models/address.dart';

class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  DateTime? _birthDate;
  final List<Address> _addresses = [];
  final _uuid = const Uuid();

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(today.year - 25),
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  void _addAddressDialog() {
    final countryCtrl = TextEditingController();
    final departmentCtrl = TextEditingController();
    final municipalityCtrl = TextEditingController();
    final streetCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar dirección'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(controller: countryCtrl, decoration: const InputDecoration(labelText: 'País')),
              TextFormField(controller: departmentCtrl, decoration: const InputDecoration(labelText: 'Departamento')),
              TextFormField(controller: municipalityCtrl, decoration: const InputDecoration(labelText: 'Municipio')),
              TextFormField(controller: streetCtrl, decoration: const InputDecoration(labelText: 'Dirección (calle)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              // Basic validations
              if (countryCtrl.text.trim().isEmpty || departmentCtrl.text.trim().isEmpty || municipalityCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Completa país/departamento/municipio')));
                return;
              }

              final addr = Address(
                id: _uuid.v4(),
                country: countryCtrl.text.trim(),
                department: departmentCtrl.text.trim(),
                city: municipalityCtrl.text.trim(),
                street: streetCtrl.text.trim(),
              );

              setState(() => _addresses.add(addr));
              Navigator.pop(ctx);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Debes elegir fecha de nacimiento')));
      return;
    }

    context.read<UsersCubit>().addUser(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      birthDate: _birthDate!,
      addresses: List.from(_addresses),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear usuario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _firstNameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lastNameCtrl,
                decoration: const InputDecoration(labelText: 'Apellido'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_birthDate == null ? 'Fecha de nacimiento' : DateFormat.yMMMMd().format(_birthDate!)),
                trailing: TextButton(onPressed: _pickDate, child: const Text('Elegir')),
              ),
              const SizedBox(height: 12),
              const Text('Direcciones', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._addresses.map((a) => Card(
                    child: ListTile(
                      title: Text('${a.country} • ${a.department} • ${a.city}'),
                      subtitle: a.street.isNotEmpty ? Text(a.street) : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_forever),
                        onPressed: () => setState(() => _addresses.removeWhere((x) => x.id == a.id)),
                      ),
                    ),
                  )),
              TextButton.icon(onPressed: _addAddressDialog, icon: const Icon(Icons.add_location), label: const Text('Agregar dirección')),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _submit, child: const Text('Crear usuario')),
            ],
          ),
        ),
      ),
    );
  }
}
