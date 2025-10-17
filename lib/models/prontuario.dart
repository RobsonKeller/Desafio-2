// Modelo reduzido do prontuário: apenas os campos solicitados
// Campos: paciente, cpf, descricao, data

class Prontuario {
  String? id;
  final String paciente; // nome do paciente
  final String cpf; // CPF (apenas números ou formatado)
  final String descricao; // observações, anotações clínicas
  final DateTime data; // data da criação/registro

  Prontuario({
    this.id,
    required this.paciente,
    required this.cpf,
    required this.descricao,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'paciente': paciente,
      'cpf': cpf,
      'descricao': descricao,
      'data': data.toIso8601String(),
    };
  }

  factory Prontuario.fromMap(String id, Map<String, dynamic> map) {
    return Prontuario(
      id: id,
      paciente: map['paciente'] ?? '',
      cpf: map['cpf'] ?? '',
      descricao: map['descricao'] ?? '',
      data: map['data'] != null
          ? DateTime.tryParse(map['data']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Pequeno helper para exibir a data em formato dd/MM/yyyy
  String dataFormatada() {
    final d = data;
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    return '$dd/$mm/$yy';
  }
}