import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class MediaPlayerScreen extends StatefulWidget {
  const MediaPlayerScreen({Key? key}) : super(key: key);

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  double _volume = 1.0;

  int _currentIndex = -1;

  // 🎵 Playlist
  final List<Map<String, String>> _playlist = [
    {
      "title": "SoundHelix Song 1",
      "url":
      "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3"
    },
    {
      "title": "SoundHelix Song 2",
      "url":
      "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3"
    },
    {
      "title": "SoundHelix Song 3",
      "url":
      "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3"
    },
  ];

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  void _setupListeners() {
    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() => _duration = duration);
    });

    _audioPlayer.onPositionChanged.listen((position) {
      setState(() => _position = position);
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() => _isPlaying = state == PlayerState.playing);
    });
  }

  Future<void> _playSong(int index) async {
    _currentIndex = index;
    await _audioPlayer.play(UrlSource(_playlist[index]["url"]!));
  }

  Future<void> _playPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
  }

  Future<void> _nextSong() async {
    if (_currentIndex < _playlist.length - 1) {
      _playSong(_currentIndex + 1);
    }
  }

  Future<void> _previousSong() async {
    if (_currentIndex > 0) {
      _playSong(_currentIndex - 1);
    }
  }

  Future<void> _stop() async {
    await _audioPlayer.stop();
    setState(() {
      _position = Duration.zero;
    });
  }

  Future<void> _seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> _setVolume(double value) async {
    setState(() => _volume = value);
    await _audioPlayer.setVolume(value);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Widget _buildPlaylist() {
    return Expanded(
      child: ListView.builder(
        itemCount: _playlist.length,
        itemBuilder: (context, index) {
          final song = _playlist[index];

          final isSelected = index == _currentIndex;

          return ListTile(
            title: Text(song["title"]!),
            leading: Icon(
              isSelected && _isPlaying ? Icons.equalizer : Icons.music_note,
              color: isSelected ? Colors.blue : Colors.grey,
            ),
            onTap: () {
              _playSong(index);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String currentTitle =
    _currentIndex == -1 ? "No track selected" : _playlist[_currentIndex]["title"]!;

    return Scaffold(
      appBar: AppBar(
          centerTitle: true,
          title: const Text("Music Player", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30, color: Colors.purple),)),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            // Album Art
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(200),
              ),
              child: const Icon(Icons.music_note, size: 100),
            ),

            const SizedBox(height: 20),

            Text(
              currentTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // Progress
            Slider(
              min: 0,
              max: _duration.inSeconds.toDouble(),
              value: _position.inSeconds
                  .clamp(0, _duration.inSeconds)
                  .toDouble(),
              onChanged: (value) {
                _seek(Duration(seconds: value.toInt()));
              },
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(_position)),
                Text(_formatDuration(_duration)),
              ],
            ),

            const SizedBox(height: 10),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous, size: 40),
                  onPressed: _previousSong,
                ),
                IconButton(
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle : Icons.play_circle,
                    size: 70,
                  ),
                  onPressed: () {
                    if (_currentIndex == -1) {
                      _playSong(0);
                    } else {
                      _playPause();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next, size: 40),
                  onPressed: _nextSong,
                ),
                IconButton(
                  icon: const Icon(Icons.stop),
                  onPressed: _stop,
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Volume
            Row(
              children: [
                const Icon(Icons.volume_down),
                Expanded(
                  child: Slider(
                    value: _volume,
                    onChanged: _setVolume,
                  ),
                ),
                const Icon(Icons.volume_up),
              ],
            ),

            const Divider(),

            // Playlist
            const Text(
              "Playlist",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            _buildPlaylist(),
          ],
        ),
      ),
    );
  }
}