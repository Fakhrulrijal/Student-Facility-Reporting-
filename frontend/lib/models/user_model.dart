class UserModel {
  final String idUser;
  final String nama;
  final String email;
  final String role;
  final String nomorInduk;
  final String? createdAt;
  final String telepon;
  final String fotoProfil;
  final String fakultas;
  final String prodi;

  UserModel({
    required this.idUser,
    required this.nama,
    required this.email,
    required this.role,
    required this.nomorInduk,
    this.createdAt,
    this.telepon = '',
    this.fotoProfil = '',
    this.fakultas = '',
    this.prodi = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUser: json['id_user'] ?? '',
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'Mahasiswa',
      nomorInduk: json['nomor_induk'] ?? '',
      createdAt: json['created_at'],
      telepon: json['telepon'] ?? '',
      fotoProfil: json['foto_profil'] ?? '',
      fakultas: json['fakultas'] ?? '',
      prodi: json['prodi'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': idUser,
      'nama': nama,
      'email': email,
      'role': role,
      'nomor_induk': nomorInduk,
      'created_at': createdAt,
      'telepon': telepon,
      'foto_profil': fotoProfil,
      'fakultas': fakultas,
      'prodi': prodi,
    };
  }

  UserModel copyWith({
    String? nama,
    String? email,
    String? role,
    String? nomorInduk,
    String? createdAt,
    String? telepon,
    String? fotoProfil,
    String? fakultas,
    String? prodi,
  }) {
    return UserModel(
      idUser: idUser,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      role: role ?? this.role,
      nomorInduk: nomorInduk ?? this.nomorInduk,
      createdAt: createdAt ?? this.createdAt,
      telepon: telepon ?? this.telepon,
      fotoProfil: fotoProfil ?? this.fotoProfil,
      fakultas: fakultas ?? this.fakultas,
      prodi: prodi ?? this.prodi,
    );
  }
}
