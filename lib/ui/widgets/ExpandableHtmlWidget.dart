import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class ExpandableHtmlWidget extends StatefulWidget {
  final String htmlData;

  const ExpandableHtmlWidget({Key? key, required this.htmlData}) : super(key: key);

  @override
  State<ExpandableHtmlWidget> createState() => _ExpandableHtmlWidgetState();
}

class _ExpandableHtmlWidgetState extends State<ExpandableHtmlWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
 // final int _maxLines = 5;
  final Duration _animationDuration = const Duration(milliseconds: 1000);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1) Collapsible text with animation
        AnimatedSize(
          duration: _animationDuration,
          curve: Curves.linear,
          child: _isExpanded
              ? _buildHtml(widget.htmlData)
              : _buildCollapsedHtml(widget.htmlData),
        ),

        const SizedBox(height: 10),

        // 2) "View More" row with lines on each side
        Row(
          children: [
            Expanded(child: Container(height: 1, color: Colors.blue)),
            InkWell(
              onTap: _toggleExpanded,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                color: Colors.transparent,
                child: Text(
                  _isExpanded ? "Hide" : "View More",
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            Expanded(child: Container(height: 1, color: Colors.blue)),
          ],
        ),
      ],
    );
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  /// Builds the full HTML view (expanded).
  Widget _buildHtml(String htmlData) {
    // Using flutter_html to render any HTML formatting
    return Html(data: htmlData);
  }

  /// Builds a truncated text version (collapsed) showing only [maxLines].
  Widget _buildCollapsedHtml(String htmlData, {int maxLines = 5}) {
    // Option A: If you only need plain text, remove HTML tags, then show:
    final String strippedText = _stripHtmlTags(htmlData);

    return Text(
      strippedText,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 16, color: Colors.black),
    );

    // Option B: If you want partial HTML, you'd need a more advanced approach
    // because flutter_html doesn't natively support maxLines.
  }

  /// Simple utility to remove HTML tags if you just want plain text in collapsed mode.
  String _stripHtmlTags(String htmlString) {
    final RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: false);
    return htmlString.replaceAll(exp, '');
  }
}
