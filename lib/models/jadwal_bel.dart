class JadwalBel {
  final String namaBel;
  final String waktu;
  final String pathAudio;

  // TODO 1
  JadwalBel({
    required this.namaBel,
    required this.waktu,
    required this.pathAudio,
  });
}

// TODO 2
List<JadwalBel> daftarJadwalBel = [
  JadwalBel(
    namaBel: 'Jam Istirahat Pertama',
    waktu: '09:30 WIB',
    pathAudio: 'audio/istirahat_pertama.mp3',
  ),
  JadwalBel(
    namaBel: 'Jam Istirahat Kedua',
    waktu: '12:00 WIB',
    pathAudio: 'audio/istirahat_kedua.mp3',
  ),
  JadwalBel(
    namaBel: 'Saatnya Pulang',
    waktu: '15:00 WIB',
    pathAudio: 'audio/saatnya_pulang.mp3',
  ),
];