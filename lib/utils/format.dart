/// Prix au format français : « 39,90 € ».
String formatPrix(double prix) =>
    '${prix.toStringAsFixed(2).replaceAll('.', ',')} €';
