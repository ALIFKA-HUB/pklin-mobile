class User {
  final int id;
  final String nama;
  final String nomorInduk;
  final String role;
  final String? kelas;
  final String? jurusan;
  final String? noWhatsapp;

  User({
    required this.id,
    required this.nama,
    required this.nomorInduk,
    required this.role,
    this.kelas,
    this.jurusan,
    this.noWhatsapp,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nama: json['nama'] ?? '',
      nomorInduk: json['nomor_induk'] ?? json['username'] ?? '',
      role: json['role'] ?? '',
      kelas: json['kelas'],
      jurusan: json['jurusan'],
      noWhatsapp: json['no_whatsapp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'nomor_induk': nomorInduk,
      'role': role,
      'kelas': kelas,
      'jurusan': jurusan,
      'no_whatsapp': noWhatsapp,
    };
  }
}
