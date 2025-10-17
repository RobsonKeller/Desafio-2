import 'package:flutter/material.dart';
import '../models/prontuario.dart';
import '../services/firestore_service.dart';
import 'package:intl/intl.dart';

class EditarProntuarioScreen extends StatefulWidget {
  final Prontuario prontuario;

  const EditarProntuarioScreen({super.key, required this.prontuario});

  @override
  State<EditarProntuarioScreen> createState() => _EditarProntuarioScreenState();
}

class _EditarProntuarioScreenState extends State<EditarProntuarioScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _pacienteController;
  late TextEditingController _cpfController;
  late TextEditingController _descricaoController;
  late DateTime _data;

  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    final p = widget.prontuario;
    _pacienteController = TextEditingController(text: p.paciente);
    _cpfController = TextEditingController(text: p.cpf);
    _descricaoController = TextEditingController(text: p.descricao);
    _data = p.data;
  }

  Future<void> _selecionarData() async {
    final selecionada = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('pt', 'BR'),
    );
    if (selecionada != null) {
      setState(() {
        _data = selecionada;
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final atualizado = Prontuario(
      id: widget.prontuario.id,
      paciente: _pacienteController.text,
      cpf: _cpfController.text,
      descricao: _descricaoController.text,
      data: _data,
    );

    await FirestoreService().updateProntuario(widget.prontuario.id!, atualizado);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prontuário atualizado com sucesso!')),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _pacienteController.dispose();
    _cpfController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Prontuário'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _pacienteController,
                decoration: const InputDecoration(labelText: 'Paciente'),
                validator: (v) => v == null || v.isEmpty ? 'Informe o nome do paciente' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _cpfController,
                decoration: const InputDecoration(labelText: 'CPF'),
                validator: (v) => v == null || v.isEmpty ? 'Informe o CPF' : null,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selecionarData,
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Data',
                      hintText: _dateFormat.format(_data),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _salvar,
                child: const Text('Salvar Alterações'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}