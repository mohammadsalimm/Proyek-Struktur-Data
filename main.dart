import 'dart:io';
import 'models.dart';
import 'struktur_data.dart';
import 'sistem.dart';

void main() {
  SistemLMS lms = SistemLMS();

  while (true) {
    print("\n" + "=" * 35);
    print("   SISTEM LMS SMKN Wongsorejo");
    print("=" * 35);
    print("1. Masuk sebagai Guru");
    print("2. Masuk sebagai Siswa");
    print("3. Keluar Sistem");
    stdout.write("Pilih akses (1-3): ");
    String? pilihan = stdin.readLineSync();

    if (pilihan == "1") {
      stdout.write("Masukkan Nama Guru: ");
      String namaInput = stdin.readLineSync() ?? "";
      Guru? guruLogin = Pencarian.cariGuru(lms.dbGuru, namaInput); // Linear Search
      
      if (guruLogin != null) {
        menuGuru(guruLogin, lms);
      } else {
        print("[!] Nama guru tidak terdaftar di sistem.");
      }
    } else if (pilihan == "2") {
      stdout.write("Masukkan Nama Siswa: ");
      String namaInput = stdin.readLineSync() ?? "";
      Siswa? siswaLogin = Pencarian.cariSiswa(lms.dbSiswa, namaInput); // Linear Search
      
      if (siswaLogin != null) {
        menuSiswa(siswaLogin, lms);
      } else {
        print("[!] Nama siswa tidak terdaftar di sistem.");
      }
    } else if (pilihan == "3") {
      print("Menyimpan seluruh data ke JSON...");
      lms.simpanData();
      print("Selesai. Sampai jumpa!");
      break;
    } else {
      print("[!] Input tidak valid.");
    }
  }
}

// ==========================================
// MENU GURU
// ==========================================
void menuGuru(Guru guru, SistemLMS lms) {
  while (true) {
    print("\n--- PANEL GURU ---");
    print("1. Cek Status Pribadi");
    print("2. Berikan Penugasan");
    print("3. Cek Status Tugas & Penilaian");
    print("4. Logout");
    stdout.write("Pilih (1-4): ");
    String? pil = stdin.readLineSync();

    if (pil == "1") {
      guru.tampilkanIdentitas();
    } 
    else if (pil == "2") {
      if (guru.daftarMapelDiampu.isEmpty) {
        print("Anda belum mengampu mata pelajaran apapun.");
        continue;
      }
      print("\n[ PILIH MATA PELAJARAN ]");
      for (int i = 0; i < guru.daftarMapelDiampu.length; i++) {
        print("${i + 1}. ${guru.daftarMapelDiampu[i].namaMapel} - Kelas ${guru.daftarMapelDiampu[i].kelas}");
      }
      stdout.write("Pilih nomor mapel: ");
      int idxMapel = (int.tryParse(stdin.readLineSync() ?? "0") ?? 0) - 1;
      
      if (idxMapel >= 0 && idxMapel < guru.daftarMapelDiampu.length) {
        stdout.write("Masukkan Judul Tugas: ");
        String judul = stdin.readLineSync() ?? "Tugas Baru";
        String idTgs = "TGS${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}";
        
        Mapel m = guru.daftarMapelDiampu[idxMapel];
        lms.dbTugas.push(Tugas(idTgs, judul, m.namaMapel, m.kelas, guru.nama, [])); // PUSH KE STACK
        lms.simpanData();
        print("[SUKSES] Tugas '$judul' berhasil dipublikasikan ke Kelas ${m.kelas}!");
      }
    } 
    else if (pil == "3") {
      List<Tugas> listTugasGuru = lms.dbTugas.toList().where((t) => t.namaGuru == guru.nama).toList();
      if (listTugasGuru.isEmpty) {
        print("Belum ada tugas yang Anda berikan.");
        continue;
      }
      
      print("\n[ DAFTAR TUGAS ANDA ]");
      for (int i = 0; i < listTugasGuru.length; i++) {
        print("${i + 1}. ${listTugasGuru[i].judul} (${listTugasGuru[i].kelasTarget}) - Terkumpul: ${listTugasGuru[i].daftarPengumpulan.length}");
      }
      stdout.write("Pilih nomor tugas untuk dinilai: ");
      int idxTgs = (int.tryParse(stdin.readLineSync() ?? "0") ?? 0) - 1;
      
      if (idxTgs >= 0 && idxTgs < listTugasGuru.length) {
        Tugas t = listTugasGuru[idxTgs];
        print("\nDetail Tugas: ${t.judul} (Kelas ${t.kelasTarget})");
        
        if (t.daftarPengumpulan.isEmpty) {
          print("Belum ada siswa yang mengumpulkan.");
        } else {
          // URUTKAN BERDASARKAN ABJAD (Bubble Sort)
          Pengurutan.urutkanBerdasarkanNama(t.daftarPengumpulan);
          
          for (int i = 0; i < t.daftarPengumpulan.length; i++) {
            var k = t.daftarPengumpulan[i];
            String stsNilai = k.nilai == null ? "Belum Dinilai" : "Nilai: ${k.nilai}";
            print("${i + 1}. ${k.namaSiswa} | File: ${k.fileTugas} | $stsNilai");
          }
          stdout.write("\nPilih nomor siswa untuk dinilai (0 untuk batal): ");
          int idxSw = (int.tryParse(stdin.readLineSync() ?? "0") ?? 0) - 1;
          
          if (idxSw >= 0 && idxSw < t.daftarPengumpulan.length) {
            stdout.write("Masukkan Nilai (0-100) untuk ${t.daftarPengumpulan[idxSw].namaSiswa}: ");
            int nilai = int.tryParse(stdin.readLineSync() ?? "0") ?? 0;
            t.daftarPengumpulan[idxSw].nilai = nilai;
            lms.simpanData();
            print("[SUKSES] Berhasil memberikan nilai $nilai kepada ${t.daftarPengumpulan[idxSw].namaSiswa}!");
          }
        }
      }
    } 
    else if (pil == "4") {
      print("Logout berhasil.");
      break;
    }
  }
}

// ==========================================
// MENU SISWA
// ==========================================
void menuSiswa(Siswa siswa, SistemLMS lms) {
  while (true) {
    print("\n--- MENU SISWA ---");
    print("1. Cek Status Identitas");
    print("2. Lihat Mapel di Kelas");
    print("3. Lihat & Kumpulkan Tugas");
    print("4. Lihat Nilai Tugas");
    print("5. Logout");
    stdout.write("Pilih (1-5): ");
    String? pil = stdin.readLineSync();

    if (pil == "1") {
      siswa.tampilkanIdentitas();
    } 
    else if (pil == "2") {
      print("\n[ DAFTAR MAPEL KELAS ${siswa.kelas} ]");
      int no = 1;
      for (var g in lms.dbGuru) {
        for (var m in g.daftarMapelDiampu) {
          if (m.kelas == siswa.kelas) {
            print("${no++}. ${m.namaMapel} (Guru: ${g.nama})");
          }
        }
      }
      if (no == 1) print("- Belum ada mapel untuk kelas ini.");
    } 
    else if (pil == "3") {
      List<Tugas> tugasKelas = lms.dbTugas.toList().where((t) => t.kelasTarget == siswa.kelas).toList();
      if (tugasKelas.isEmpty) {
        print("Hore! Belum ada tugas untuk kelasmu.");
        continue;
      }

      print("\n[ DAFTAR TUGAS KELAS ]");
      for (int i = 0; i < tugasKelas.length; i++) {
        bool sdhKumpul = tugasKelas[i].daftarPengumpulan.any((p) => p.namaSiswa == siswa.nama);
        String sts = sdhKumpul ? "[Selesai]" : "[Belum]";
        print("${i + 1}. $sts ${tugasKelas[i].judul} (${tugasKelas[i].namaMapel})");
      }
      
      stdout.write("Pilih nomor tugas untuk dikerjakan (0 untuk batal): ");
      int idx = (int.tryParse(stdin.readLineSync() ?? "0") ?? 0) - 1;
      
      if (idx >= 0 && idx < tugasKelas.length) {
        Tugas t = tugasKelas[idx];
        if (t.daftarPengumpulan.any((p) => p.namaSiswa == siswa.nama)) {
          print("[!] Kamu sudah mengumpulkan tugas ini.");
        } else {
          stdout.write("Masukkan nama file jawaban beserta ekstensi (misal: jawaban.pdf): ");
          String file = stdin.readLineSync() ?? "file_kosong.pdf";
          t.daftarPengumpulan.add(Pengumpulan(siswa.nama, file));
          lms.simpanData();
          print("[SUKSES] Berhasil mengumpulkan file '$file'!");
        }
      }
    } 
    else if (pil == "4") {
      print("\n[ REKAP NILAI TUGAS ]");
      bool adaNilai = false;
      List<Tugas> semuaTugas = lms.dbTugas.toList();
      for (var t in semuaTugas) {
        for (var k in t.daftarPengumpulan) {
          if (k.namaSiswa == siswa.nama && k.nilai != null) {
            print("- ${t.judul} (${t.namaMapel}) : Skor ${k.nilai}");
            adaNilai = true;
          }
        }
      }
      if (!adaNilai) print("Belum ada tugas yang dinilai oleh guru.");
    } 
    else if (pil == "5") {
      print("Logout berhasil.");
      break;
    }
  }
}