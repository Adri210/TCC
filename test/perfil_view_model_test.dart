import 'package:flutter_test/flutter_test.dart';
import 'package:palletsort/data/models/user_profile.dart';
import 'package:palletsort/data/repositories/profile_repository.dart';
import 'package:palletsort/view_models/perfil_view_model.dart';

void main() {
  group('PerfilViewModel', () {
    test('carrega e atualiza dados usando o repositorio', () async {
      final repository = _FakeProfileRepository();
      final viewModel = PerfilViewModel(repository: repository);

      await viewModel.loadProfile();
      expect(viewModel.profile?.name, 'Marcos Oliveira');
      expect(viewModel.errorMessage, isNull);

      final saved = await viewModel.updatePersonalData(
        name: 'Marcos Teste',
        email: 'marcos.teste@palletsort.com.br',
        phone: '+55 11 90000-0000',
        department: 'Qualidade',
      );

      expect(saved, isTrue);
      expect(viewModel.profile?.name, 'Marcos Teste');
      expect(viewModel.profile?.department, 'Qualidade');
      expect(repository.updateCalls, 1);
    });

    test('encerra a sessao pelo repositorio', () async {
      final repository = _FakeProfileRepository();
      final viewModel = PerfilViewModel(repository: repository);

      expect(await viewModel.logout(), isTrue);
      expect(repository.loggedOut, isTrue);
    });
  });
}

class _FakeProfileRepository implements ProfileRepository {
  UserProfile profile = const UserProfile(
    operatorId: 'OP-0024',
    name: 'Marcos Oliveira',
    email: 'marcos@palletsort.com.br',
    phone: '+55 11 98888-0000',
    department: 'Triagem',
    distributionCenter: 'CD São Paulo',
    jobTitle: 'Operador logístico',
    shift: 'Turno A',
    status: 'Ativo',
    role: 'operador',
    language: 'Português (BR)',
    notificationsEnabled: true,
    twoFactorEnabled: true,
    lastAccess: null,
    accessHistory: [],
  );
  int updateCalls = 0;
  bool loggedOut = false;

  @override
  Future<UserProfile> loadProfile() async => profile;

  @override
  Future<UserProfile> updateProfile(UserProfile updated) async {
    updateCalls++;
    profile = updated;
    return profile;
  }

  @override
  Future<void> logout() async {
    loggedOut = true;
  }
}
