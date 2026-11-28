import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_sekolah.dart';

class TabVideoPage extends StatefulWidget {
  @override
  State<TabVideoPage> createState() {
    return _TabVideoPageState();
  }
}

class _TabVideoPageState extends State<TabVideoPage> {
  VideoPlayerController? videoController;
  bool isReady = false;
  int selectedIndex = 0;

  // [PERBAIKAN] status error supaya kegagalan memuat video tidak diam-diam
  bool isError = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    if (daftarVideoSekolah.isNotEmpty) {
      loadVideo(daftarVideoSekolah[selectedIndex]);
    }
  }

  void loadVideo(VideoSekolah video) {
    isReady = false;
    isError = false;
    errorMessage = '';

    if (video.isStreaming) {
      // TODO 16
      videoController = VideoPlayerController.networkUrl(
        Uri.parse(video.sumber),
      );
    } else {
      // TODO 17
      videoController = VideoPlayerController.asset(video.sumber);
    }

    // supaya buffering, ikon Play/Pause, dan progres ikut ter-update
    final controllerBaru = videoController!;
    controllerBaru.addListener(() {
      if (mounted && controllerBaru == videoController) {
        setState(() {});
      }
    });

    // TODO 18
    controllerBaru.initialize().then((_) {
      if (mounted && controllerBaru == videoController) {
        setState(() {
          isReady = true;
        });
      }
    }).catchError((error) {
      // [PERBAIKAN] tampilkan dan catat error (URL salah, tidak ada internet, dll.)
      debugPrint('GAGAL MEMUAT VIDEO (${video.sumber}): $error');
      if (mounted && controllerBaru == videoController) {
        setState(() {
          isError = true;
          errorMessage = error.toString();
        });
      }
    });
  }

  void selectVideo(int index) {
    videoController?.dispose();
    setState(() {
      videoController = null;
      isReady = false;
      isError = false;
      errorMessage = '';
      selectedIndex = index;
    });
    loadVideo(daftarVideoSekolah[index]);
  }

  @override
  void dispose() {
    // TODO 19
    videoController?.dispose();
    super.dispose();
  }

  // TODO 20
  Widget buildVideoPlayer() {
    if (!isReady || videoController == null) {
      return SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: AspectRatio(
        aspectRatio: videoController!.value.aspectRatio,
        child: VideoPlayer(videoController!),
      ),
    );
  }

  // [PERBAIKAN] tampilan ketika video gagal dimuat
  Widget buildErrorView() {
    return Container(
      alignment: Alignment.center,
      constraints: BoxConstraints(minHeight: 180),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 36),
          SizedBox(height: 8),
          Text(
            'Video gagal dimuat. Periksa koneksi internet atau URL video.',
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            errorMessage,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
          TextButton(
            onPressed: () {
              selectVideo(selectedIndex);
            },
            child: Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  // TODO 21
  Widget buildBufferingIndicator() {
    if (videoController?.value.isBuffering ?? false) {
      return Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('Memuat streaming video...'),
      );
    }
    return SizedBox.shrink();
  }

  // TODO 22
  Widget buildVideoProgress() {
    if (!isReady || videoController == null) {
      return SizedBox.shrink();
    }
    return VideoProgressIndicator(videoController!, allowScrubbing: true);
  }

  // TODO 23
  void togglePlayPause() {
    if (!isReady || videoController == null) {
      return;
    }
    setState(() {
      if (videoController!.value.isPlaying) {
        videoController!.pause();
      } else {
        videoController!.play();
      }
    });
  }

  // TODO 24
  Future<void> seekSeconds(int offsetSeconds) async {
    if (!isReady || videoController == null) {
      return;
    }
    Duration currentPosition = videoController!.value.position;
    Duration targetPosition = currentPosition + Duration(seconds: offsetSeconds);
    if (targetPosition < Duration.zero) {
      targetPosition = Duration.zero;
    }
    if (targetPosition > videoController!.value.duration) {
      targetPosition = videoController!.value.duration;
    }
    await videoController!.seekTo(targetPosition);
  }

  @override
  Widget build(BuildContext context) {
    String activeTitle = daftarVideoSekolah.isNotEmpty
        ? daftarVideoSekolah[selectedIndex].judul
        : 'Belum ada video';
    String activeDesc = daftarVideoSekolah.isNotEmpty
        ? daftarVideoSekolah[selectedIndex].keterangan
        : '';
    bool isVideoPlaying = isReady && (videoController?.value.isPlaying ?? false);

    // [PERBAIKAN] seluruh halaman bisa di-scroll (mencegah RenderFlex overflow)
    // dan lebarnya dibatasi 600 agar video tidak terlalu besar di layar lebar
    return Padding(
      padding: EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        isError ? buildErrorView() : buildVideoPlayer(),
                        buildBufferingIndicator(),
                        SizedBox(height: 10),
                        buildVideoProgress(),
                        SizedBox(height: 10),
                        Text(
                          activeTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          activeDesc,
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              // [PERBAIKAN] tombol nonaktif sebelum video siap
                              onPressed: isReady
                                  ? () {
                                      seekSeconds(-5);
                                    }
                                  : null,
                              icon: Icon(Icons.replay_5),
                              label: Text('-5s'),
                            ),
                            SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: isReady
                                  ? () {
                                      togglePlayPause();
                                    }
                                  : null,
                              icon: Icon(
                                isVideoPlaying ? Icons.pause : Icons.play_arrow,
                              ),
                              label: Text(isVideoPlaying ? 'Pause' : 'Play'),
                            ),
                            SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: isReady
                                  ? () {
                                      seekSeconds(5);
                                    }
                                  : null,
                              icon: Icon(Icons.forward_5),
                              label: Text('+5s'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Daftar Video',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                // [PERBAIKAN] Expanded dihapus; ListView mengikuti tinggi isinya
                // dan scroll ditangani oleh SingleChildScrollView di atas
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: daftarVideoSekolah.length,
                  itemBuilder: (context, index) {
                    VideoSekolah item = daftarVideoSekolah[index];
                    bool aktif = index == selectedIndex;
                    return Card(
                      margin: EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Container(
                          width: 64,
                          height: 44,
                          decoration: BoxDecoration(
                            color: aktif
                                ? Color(0xFF0F766E)
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: aktif ? Colors.white : Colors.black54,
                          ),
                        ),
                        title: Text(
                          item.judul,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(item.keterangan),
                        selected: aktif,
                        onTap: () {
                          selectVideo(index);
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}