import '../../recommendation/domain/place_suggestion.dart';
import '../../../../core/utils/currency_formatter.dart';

class AiChatEngine {
  String generateResponse(
    String userMessage,
    List<PlaceSuggestion> places,
    PlaceSuggestion? selectedPlace,
    double currentBudget,
    int groupSize,
    bool hasLocation,
    double latitude,
    double longitude,
  ) {
    final lower = userMessage.toLowerCase();
    if (lower.contains('halo') || lower.contains('hai') || lower.contains('selamat')) {
      return 'Halo! Saya AI Nongkrong kamu. Saya bisa bantu cari tempat nongkrong nyata, hitung anggaran, dan berikan rekomendasi lanjutannya.';
    }
    if (!hasLocation) {
      return 'Saya belum bisa mendapatkan lokasi kamu. Tolong aktifkan izin GPS dan muat ulang lokasi agar saya bisa mencari tempat nongkrong terdekat.';
    }
    if (lower.contains('lokasi') || lower.contains('peta') || lower.contains('maps')) {
      return 'Posisi kamu sekarang adalah lat ${latitude.toStringAsFixed(5)}, lon ${longitude.toStringAsFixed(5)}. Saya sudah menampilkan peta dan rute ke tempat terpilih.';
    }
    if (lower.contains('menu') || lower.contains('daftar menu') || lower.contains('harga')) {
      if (selectedPlace != null) {
        final menu = selectedPlace.menu.map((item) => '${item.name} ${CurrencyFormatter.format(item.price)}').join(', ');
        return 'Menu di ${selectedPlace.name}: $menu. Silakan pilih menu yang ingin dicoba atau tinggal klik selesai untuk mencatat pengeluaran.';
      }
      return 'Belum ada tempat yang dipilih. Saya sarankan pilih tempat dari daftar rekomendasi agar saya bisa tampilkan menu dan harga aslinya.';
    }
    if (lower.contains('rekomendasi') || lower.contains('pilih') || lower.contains('tempat')) {
      if (selectedPlace != null) {
        final next = places.firstWhere((place) => place.id != selectedPlace.id, orElse: () => selectedPlace);
        return 'Saya sudah pilih ${selectedPlace.name} untuk kamu. Jika ingin alternatif lain, saya rekomendasikan ${next.name} dengan rating ${next.rating} dan menu unggulan ${next.menu.first.name} seharga ${CurrencyFormatter.format(next.menu.first.price)}.';
      }
      if (places.isNotEmpty) {
        final first = places.first;
        final menu = first.menu.first;
        return 'Saya rekomendasikan ${first.name} di ${first.address}. Menu unggulannya adalah ${menu.name} seharga ${CurrencyFormatter.format(menu.price)}. Klik kartu tempat tersebut untuk memilih.';
      }
      return 'Saya belum menemukan tempat yang cocok. Coba muat ulang lokasi jika jaringan atau GPS bermasalah.';
    }
    if (lower.contains('selesai') || lower.contains('sudah') && lower.contains('nongkrong')) {
      return 'Silakan masukkan total pengeluaran di kolom anggaran, lalu klik tombol "Selesai Nongkrong/Makan". Saya akan hitung sisa saldo dan berikan rekomendasi tempat lanjutan.';
    }
    if (lower.contains('saldo') || lower.contains('anggaran') || lower.contains('sisa')) {
      final budget = currentBudget > 0 ? CurrencyFormatter.format(currentBudget) : 'belum diset';
      return 'Anggaran saat ini $budget. Jika sudah selesai nongkrong, beri tahu saya total pengeluaran agar saya bisa hitung sisa saldo.';
    }
    if (lower.contains('lanjut') || lower.contains('makan lagi') || lower.contains('ngopi lagi') || lower.contains('next')) {
      if (places.isNotEmpty) {
        final next = selectedPlace == null ? places.first : places.firstWhere((place) => place.id != selectedPlace.id, orElse: () => selectedPlace);
        return 'Untuk lanjut nongkrong, saya rekomendasikan ${next.name}. Alamat: ${next.address}. Menu unggulan: ${next.menu.first.name} ${CurrencyFormatter.format(next.menu.first.price)}.';
      }
      return 'Saya butuh data tempat untuk memberikan rekomendasi selanjutnya. Muat ulang lokasi terlebih dahulu.';
    }
    if (lower.contains('berapa') && lower.contains('orang')) {
      final perPerson = groupSize > 0 ? CurrencyFormatter.format(currentBudget / groupSize) : 'belum tersedia';
      return 'Jika anggaran total ${CurrencyFormatter.format(currentBudget)} untuk $groupSize orang, maka tiap orang sekitar $perPerson.';
    }
    if (lower.contains('terima kasih') || lower.contains('thanks')) {
      return 'Sama-sama! Kalau perlu rekomendasi tempat nongkrong atau rekap pengeluaran, tinggal bilang saja.';
    }
    if (selectedPlace != null) {
      return 'Saya sudah siap bantu di ${selectedPlace.name}. Kamu bisa tanya menu, lokasi, atau minta rekomendasi lanjutan.';
    }
    return 'Kirimkan pertanyaan spesifik, misalnya: "Rekomendasi tempat nongkrong", "Tampilkan menu", "Berapa sisa saldo", atau "Selesai nongkrong".';
  }
}
