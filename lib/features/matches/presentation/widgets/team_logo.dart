import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class TeamLogo extends StatelessWidget {
  final String? url;
  final double size;

  const TeamLogo({super.key, this.url, this.size = 32});

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return _placeholder();
    return CachedNetworkImage(
      imageUrl: url!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      placeholder: (context, url) => _placeholder(),
      errorWidget: (context, url, error) => _placeholder(),
    );
  }

  Widget _placeholder() => SizedBox(
        width: size,
        height: size,
        child: Icon(
          Icons.sports_soccer_rounded,
          size: size * 0.7,
          color: Colors.grey.shade600,
        ),
      );
}
