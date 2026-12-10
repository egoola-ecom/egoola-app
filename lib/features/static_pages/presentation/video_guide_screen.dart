import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// A full-bleed "watch the how-to video" screen — mirrors egoola-web's
/// `/buyer/get-service`, `/buyer/sell-service`, and `/buyer/create-account`
/// pages, each of which is just a title and an embedded YouTube video.
/// Flutter has no first-party inline YouTube embed here, so this opens the
/// video in the device's browser/YouTube app instead.
class VideoGuideScreen extends StatelessWidget {
  const VideoGuideScreen({super.key, required this.title, required this.youtubeUrl});

  final String title;
  final String youtubeUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.play_circle_fill, size: 72),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => launchUrl(Uri.parse(youtubeUrl), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Watch the video'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
