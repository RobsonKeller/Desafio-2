import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prontuario.dart';
import '../services/firestore_service.dart';

class FormularioProntuarioScreen extends StatefulWidget {
  const FormularioProntuarioScreen({super.key});

  @override
  State<FormularioProntuarioScreen> createState() => _FormularioProntuarioScreenState();
}

class _FormularioProntuarioScreenState extends State<FormularioProntuarioScreen> {
  final _formKey = GlobalKey<FormState>();

  final _pacienteController = TextEditingController();
  final _cpfController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _dataController = TextEditingController();

  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  Future<void> _selecionarData() async {
    final DateTime? selecionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('pt', 'BR'),
    );
    if (selecionada != null) {
      setState(() {
        _dataController.text = _dateFormat.format(selecionada);
      });
    }
  }

  Future<void> _salvar() async {
    if (_formKey.currentState!.validate()) {
      try {
        final data = _dateFormat.parse(_dataController.text);

        final novoProntuario = Prontuario(
          paciente: _pacienteController.text,
          cpf: _cpfController.text,
          descricao: _descricaoController.text,
          data: data,
        );

        await FirestoreService().adicionarProntuario(novoProntuario);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Prontuário salvo com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pacienteController.dispose();
    _cpfController.dispose();
    _descricaoController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Prontuário'),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _pacienteController,
                  decoration: const InputDecoration(labelText: 'Paciente'),
                  validator: (v) => v!.isEmpty ? 'Informe o nome do paciente' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _cpfController,
                  decoration: const InputDecoration(labelText: 'CPF'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Informe o CPF' : null,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _selecionarData,
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: _dataController,
                      decoration: const InputDecoration(
                        labelText: 'Data',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      validator: (v) => v!.isEmpty ? 'Selecione a data' : null,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descricaoController,
                  decoration: const InputDecoration(labelText: 'Descrição'),
                  maxLines: 3,
                  validator: (v) => v!.isEmpty ? 'Informe a descrição' : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _salvar,
                  icon: const Icon(Icons.save),
                  label: const Text('Salvar Prontuário'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
