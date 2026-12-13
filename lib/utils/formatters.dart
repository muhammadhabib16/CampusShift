import 'package:intl/intl.dart';

String formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return '${isNegative ? '-' : ''}Rp$buffer';
}

String formatJarak(double? meter) {
  if (meter == null || meter.isNaN || meter.isInfinite || meter < 0) {
    return '—';
  }
  if (meter < 1000) {
    return '${meter.round()} m';
  }
  final km = (meter / 1000).toStringAsFixed(1).replaceAll('.', ',');
  return '$km km';
}

String formatTanggalWib(DateTime value) {
  final local = value.toLocal();
  final formatted = DateFormat("dd MMM yyyy, HH.mm", 'id_ID').format(local);
  return '$formatted WIB';
}

String formatTanggal(DateTime value) => formatTanggalWib(value);

String formatWaktuRelatif(DateTime value) {
  final now = DateTime.now();
  final local = value.toLocal();
  final diff = now.difference(local);

  if (diff.isNegative) {
    final futureDiff = local.difference(now);
    if (futureDiff.inDays == 0 && local.day == now.day) {
      return 'Hari ini, ${DateFormat('HH.mm', 'id_ID').format(local)} WIB';
    } else if (futureDiff.inDays <= 1 && local.day == now.day + 1) {
      return 'Besok, ${DateFormat('HH.mm', 'id_ID').format(local)} WIB';
    } else {
      return formatTanggalWib(local);
    }
  }

  if (diff.inSeconds < 60) {
    return 'Baru saja';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes} menit lalu';
  } else if (diff.inHours < 24) {
    return '${diff.inHours} jam lalu';
  } else if (diff.inDays < 7) {
    return '${diff.inDays} hari lalu';
  } else {
    return DateFormat('dd MMM yyyy', 'id_ID').format(local);
  }
}

String formatSkor(double? rating, [int? reviewCount]) {
  if (rating == null || rating <= 0) {
    return 'Belum ada ulasan';
  }
  final scoreStr = rating.toStringAsFixed(1).replaceAll('.', ',');
  if (reviewCount == null || reviewCount <= 0) {
    return scoreStr;
  }
  return '$scoreStr ($reviewCount ulasan)';
}

String formatRating(double rating, {int? reviewCount}) {
  return formatSkor(rating, reviewCount);
}
