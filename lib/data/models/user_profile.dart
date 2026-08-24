class AccessHistoryItem {
  const AccessHistoryItem({
    required this.dateTime,
    required this.device,
    required this.location,
  });

  final String dateTime;
  final String device;
  final String location;

  factory AccessHistoryItem.fromJson(Map<String, dynamic> json) {
    return AccessHistoryItem(
      dateTime: json['data_hora'] as String? ?? '',
      device: json['dispositivo'] as String? ?? '',
      location: json['local'] as String? ?? '',
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.operatorId,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.distributionCenter,
    required this.jobTitle,
    required this.shift,
    required this.status,
    required this.role,
    required this.language,
    required this.notificationsEnabled,
    required this.twoFactorEnabled,
    required this.lastAccess,
    required this.accessHistory,
  });

  final String operatorId;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String distributionCenter;
  final String jobTitle;
  final String shift;
  final String status;
  final String role;
  final String language;
  final bool notificationsEnabled;
  final bool twoFactorEnabled;
  final DateTime? lastAccess;
  final List<AccessHistoryItem> accessHistory;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'PS';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return '$first$last'.toUpperCase();
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final history = json['historico_acessos'] as List<dynamic>? ?? const [];
    return UserProfile(
      operatorId: json['id_operador'] as String? ?? '',
      name: json['nome'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['telefone'] as String? ?? '',
      department: json['setor'] as String? ?? '',
      distributionCenter: json['centro_distribuicao'] as String? ?? '',
      jobTitle: json['cargo'] as String? ?? '',
      shift: json['turno'] as String? ?? '',
      status: json['status'] as String? ?? '',
      role: json['role'] as String? ?? '',
      language: json['idioma'] as String? ?? 'Português (BR)',
      notificationsEnabled: json['notificacoes_ativas'] as bool? ?? true,
      twoFactorEnabled: json['dois_fatores_ativo'] as bool? ?? false,
      lastAccess: DateTime.tryParse(json['ultimo_acesso'] as String? ?? ''),
      accessHistory: history
          .whereType<Map<String, dynamic>>()
          .map(AccessHistoryItem.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toUpdateJson() => {
    'nome': name,
    'email': email,
    'telefone': phone,
    'setor': department,
    'idioma': language,
    'notificacoes_ativas': notificationsEnabled,
  };

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? department,
    String? language,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      operatorId: operatorId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      distributionCenter: distributionCenter,
      jobTitle: jobTitle,
      shift: shift,
      status: status,
      role: role,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      twoFactorEnabled: twoFactorEnabled,
      lastAccess: lastAccess,
      accessHistory: accessHistory,
    );
  }
}
