import 'models.dart';

// 1. STACK (Tumpukan - LIFO) 
class NodeTugas {
  Tugas data;
  NodeTugas? next;
  NodeTugas(this.data);
}

class StackTugas {
  NodeTugas? top;

  void push(Tugas tugasBaru) {
    NodeTugas newNode = NodeTugas(tugasBaru);
    newNode.next = top;
    top = newNode; 
  }

  // Mengubah Stack menjadi List agar mudah di-loop (tanpa menghapus isi stack)
  List<Tugas> toList() {
    List<Tugas> list = [];
    NodeTugas? current = top;
    while (current != null) {
      list.add(current.data);
      current = current.next;
    }
    return list;
  }
}

// 2. SEARCHING (Linear Search)
class Pencarian {
  static Guru? cariGuru(List<Guru> daftarGuru, String nama) {
    for (int i = 0; i < daftarGuru.length; i++) {
      if (daftarGuru[i].nama.toLowerCase() == nama.toLowerCase()) return daftarGuru[i];
    }
    return null;
  }

  static Siswa? cariSiswa(List<Siswa> daftarSiswa, String nama) {
    for (int i = 0; i < daftarSiswa.length; i++) {
      if (daftarSiswa[i].nama.toLowerCase() == nama.toLowerCase()) return daftarSiswa[i];
    }
    return null;
  }
}

// 3. SORTING (Bubble Sort)
class Pengurutan {
  // Mengurutkan daftar pengumpulan tugas berdasarkan abjad nama siswa
  static void urutkanBerdasarkanNama(List<Pengumpulan> daftar) {
    int n = daftar.length;
    for (int i = 0; i < n - 1; i++) {
      for (int j = 0; j < n - i - 1; j++) {
        if (daftar[j].namaSiswa.compareTo(daftar[j + 1].namaSiswa) > 0) {
          // Tukar posisi
          Pengumpulan temp = daftar[j];
          daftar[j] = daftar[j + 1];
          daftar[j + 1] = temp;
        }
      }
    }
  }
}