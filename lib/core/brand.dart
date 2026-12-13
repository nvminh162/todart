import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

// Tách logo tĩnh như một component con để dễ đọc bố cục màn hình.
class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Transform.rotate(
          angle: -0.12,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9383FF), Color(0xFF5642CE)],
              ),
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white),
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'Todart',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
        ),
      ],
    );
  }
}

// Dùng lại SVG từ web. Giới hạn chiều rộng để tranh không che nội dung.
class Landscape extends StatelessWidget {
  const Landscape({super.key, required this.child, this.rounded = true});
  final Widget child;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(rounded ? 22 : 0),
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0xff312c5a), Color(0xff494576)]
              : const [Color(0xffefedff), Color(0xffe0e3ff)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: 0,
            child: SvgPicture.asset(
              'assets/scene.svg',
              width: (MediaQuery.sizeOf(context).width * .70)
                  .clamp(190, 285)
                  .toDouble(),
            ),
          ),
          Padding(padding: const EdgeInsets.all(22), child: child),
        ],
      ),
    );
  }
}
