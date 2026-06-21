import 'dart:io';
import 'dart:convert';
import 'models.dart';
import 'struktur_data.dart';

class SistemLMS {
  List<Siswa> dbSiswa = [];
  List<Guru> dbGuru = [];
  StackTugas dbTugas = StackTugas(); // Stack buatan

  final String fileSiswa = 'siswa.json';
  final String fileGuru = 'guru.json';
  final String fileTugas = 'tugas.json';

  SistemLMS() {
    muatData();
  }

  void muatData() {
    // Muat Siswa
    if (File(fileSiswa).existsSync()) {
      var jsonList = jsonDecode(File(fileSiswa).readAsStringSync()) as List;
      dbSiswa = jsonList.map((j) => Siswa.fromJson(j)).toList();
    } else {
      // Mock Data Awal
      dbSiswa.add(Siswa("Akbar", "1001", "XI AKL 1"));
      dbSiswa.add(Siswa("Irfa", "1002", "XI AKL 1"));
    }

    // Muat Guru
    if (File(fileGuru).existsSync()) {
      var jsonList = jsonDecode(File(fileGuru).readAsStringSync()) as List;
      dbGuru = jsonList.map((j) => Guru.fromJson(j)).toList();
    } else {
      // Mock Data Awal
      dbGuru.add(Guru("Zaini", "1985", [Mapel("Akuntansi Dasar", "XI AKL 1"), Mapel("Komputer Akuntansi", "XI AKL 2")]));
    }

    // Muat Tugas ke Stack
    if (File(fileTugas).existsSync()) {
      var jsonList = jsonDecode(File(fileTugas).readAsStringSync()) as List;
      // Karena Stack bacanya LIFO, maka push dari urutan terbalik agar yang terbaru di top
      for (var j in jsonList.reversed) {
        dbTugas.push(Tugas.fromJson(j));
      }
    }
  }

  void simpanData() {
    File(fileSiswa).writeAsStringSync(jsonEncode(dbSiswa.map((e) => e.toJson()).toList()));
    File(fileGuru).writeAsStringSync(jsonEncode(dbGuru.map((e) => e.toJson()).toList()));
    
    // Stack ke List - di-save
    File(fileTugas).writeAsStringSync(jsonEncode(dbTugas.toList().map((e) => e.toJson()).toList()));
  }
}