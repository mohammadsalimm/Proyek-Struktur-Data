// ABSTRACTION & ENCAPSULATION 
abstract class User {
  String _nama;

  User(this._nama);

  String get nama => _nama;

  // Polymorphism
  void tampilkanIdentitas();
} 

// INHERITANCE 
class Siswa extends User {
  String _nik;
  String _kelas;

  Siswa(String nama, this._nik, this._kelas) : super(nama);

  String get nik => _nik;
  String get kelas => _kelas;

  @override
  void tampilkanIdentitas() {
    print("\n[ STATUS IDENTITAS SISWA ]");
    print("Nama  : $nama");
    print("NIK   : $_nik");
    print("Kelas : $_kelas");
  }

  Map<String, dynamic> toJson() => {'nama': nama, 'nik': _nik, 'kelas': _kelas};
  factory Siswa.fromJson(Map<String, dynamic> json) => Siswa(json['nama'], json['nik'], json['kelas']);
}

class Mapel {
  String namaMapel;
  String kelas;
  Mapel(this.namaMapel, this.kelas);

  Map<String, dynamic> toJson() => {'namaMapel': namaMapel, 'kelas': kelas};
  factory Mapel.fromJson(Map<String, dynamic> json) => Mapel(json['namaMapel'], json['kelas']);
}

class Guru extends User {
  String _nip;
  List<Mapel> daftarMapelDiampu;

  Guru(String nama, this._nip, this.daftarMapelDiampu) : super(nama);

  String get nip => _nip;

  @override
  void tampilkanIdentitas() {
    print("\n[ STATUS PRIBADI GURU ]");
    print("Nama : $nama");
    print("NIP  : $_nip");
    print("Mata Pelajaran yang Diampu:");
    if (daftarMapelDiampu.isEmpty) print("- Belum ada mapel");
    for (int i = 0; i < daftarMapelDiampu.length; i++) {
      print("  ${i + 1}. ${daftarMapelDiampu[i].namaMapel} (Kelas ${daftarMapelDiampu[i].kelas})");
    }
  }

  Map<String, dynamic> toJson() => {
    'nama': nama, 'nip': _nip, 
    'daftarMapelDiampu': daftarMapelDiampu.map((m) => m.toJson()).toList()
  };
  
  factory Guru.fromJson(Map<String, dynamic> json) {
    var mapelList = (json['daftarMapelDiampu'] as List).map((m) => Mapel.fromJson(m)).toList();
    return Guru(json['nama'], json['nip'], mapelList);
  }
}

class Pengumpulan {
  String namaSiswa;
  String fileTugas;
  int? nilai;

  Pengumpulan(this.namaSiswa, this.fileTugas, {this.nilai});

  Map<String, dynamic> toJson() => {'namaSiswa': namaSiswa, 'fileTugas': fileTugas, 'nilai': nilai};
  factory Pengumpulan.fromJson(Map<String, dynamic> json) => Pengumpulan(json['namaSiswa'], json['fileTugas'], nilai: json['nilai']);
}

class Tugas {
  String idTugas;
  String judul;
  String namaMapel;
  String kelasTarget;
  String namaGuru;
  List<Pengumpulan> daftarPengumpulan;

  Tugas(this.idTugas, this.judul, this.namaMapel, this.kelasTarget, this.namaGuru, this.daftarPengumpulan);

  Map<String, dynamic> toJson() => {
    'idTugas': idTugas, 'judul': judul, 'namaMapel': namaMapel, 'kelasTarget': kelasTarget, 'namaGuru': namaGuru,
    'daftarPengumpulan': daftarPengumpulan.map((p) => p.toJson()).toList()
  };

  factory Tugas.fromJson(Map<String, dynamic> json) {
    var pList = (json['daftarPengumpulan'] as List).map((p) => Pengumpulan.fromJson(p)).toList();
    return Tugas(json['idTugas'], json['judul'], json['namaMapel'], json['kelasTarget'], json['namaGuru'], pList);
  }
}