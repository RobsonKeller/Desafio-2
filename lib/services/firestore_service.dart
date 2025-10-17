import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/prontuario.dart';

class FirestoreService {
  final CollectionReference<Map<String, dynamic>> _prontuarios =
      FirebaseFirestore.instance.collection('prontuarios');

  /// 🟢 Adiciona um novo prontuário no Firestore
  Future<void> adicionarProntuario(Prontuario prontuario) async {
    try {
      await _prontuarios.add(prontuario.toMap());
      print('✅ [Firestore] Prontuário adicionado com sucesso!');
    } on FirebaseException catch (e) {
      print('❌ [Firestore] Erro Firebase ao adicionar prontuário: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ [Firestore] Erro desconhecido ao adicionar prontuário: $e');
      rethrow;
    }
  }

  /// 🔵 Retorna um stream com todos os prontuários (ordenados por data)
  Stream<List<Prontuario>> listarProntuarios() {
    return _prontuarios.orderBy('data', descending: true).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          try {
            return Prontuario.fromMap(doc.id, doc.data());
          } catch (e) {
            print('⚠️ [Firestore] Erro ao converter documento ${doc.id}: $e');
            return Prontuario(
              id: doc.id,
              paciente: 'Desconhecido',
              cpf: '',
              descricao: 'Erro ao ler dados',
              data: DateTime.now(),
            );
          }
        }).toList();
      },
    );
  }

  /// 🟡 Retorna um único prontuário pelo ID
  Future<Prontuario?> getProntuarioPorId(String id) async {
    try {
      final doc = await _prontuarios.doc(id).get();
      if (!doc.exists || doc.data() == null) return null;
      return Prontuario.fromMap(doc.id, doc.data()!);
    } catch (e) {
      print('❌ [Firestore] Erro ao buscar prontuário $id: $e');
      return null;
    }
  }

  /// 🟠 Atualiza um prontuário existente
  Future<void> updateProntuario(String id, Prontuario prontuario) async {
    try {
      await _prontuarios.doc(id).update(prontuario.toMap());
      print('✏️ [Firestore] Prontuário $id atualizado com sucesso.');
    } on FirebaseException catch (e) {
      print('❌ [Firestore] Erro Firebase ao atualizar prontuário: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ [Firestore] Erro desconhecido ao atualizar prontuário: $e');
      rethrow;
    }
  }

  /// 🔴 Deleta um prontuário pelo ID
  Future<void> deletarProntuario(String id) async {
    try {
      await _prontuarios.doc(id).delete();
      print('🗑️ [Firestore] Prontuário $id deletado com sucesso.');
    } on FirebaseException catch (e) {
      print('❌ [Firestore] Erro Firebase ao deletar prontuário: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ [Firestore] Erro desconhecido ao deletar prontuário: $e');
      rethrow;
    }
  }

  /// 🔍 Pesquisa por nome do paciente
  Stream<List<Prontuario>> buscarPorPaciente(String nome) {
    return _prontuarios
        .where('paciente', isGreaterThanOrEqualTo: nome)
        .where('paciente', isLessThanOrEqualTo: '$nome\uf8ff')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Prontuario.fromMap(doc.id, doc.data())).toList());
  }

  /// 📊 Conta o total de prontuários
  Future<int> contarProntuarios() async {
    try {
      final snapshot = await _prontuarios.get();
      return snapshot.size;
    } catch (e) {
      print('⚠️ [Firestore] Erro ao contar prontuários: $e');
      return 0;
    }
  }
}
