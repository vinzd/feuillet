import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../l10n/l10n_extension.dart';
import '../services/pdf_page_cache_service.dart';

/// A single PDF page with caching support.
///
/// This widget renders a single page from a PDF document using the
/// [PdfPageCacheService] for efficient caching and pre-rendering.
class CachedPdfPage extends StatefulWidget {
  const CachedPdfPage({
    required this.document,
    required this.pageNumber,
    this.backgroundDecoration,
    this.onPageRendered,
    this.fit = BoxFit.contain,
    this.annotationOverlay,
    this.colorFilter,
    super.key,
  });

  /// The PDF document to render a page from
  final PdfDocument document;

  /// The page number to render (1-indexed)
  final int pageNumber;

  /// Background decoration for the page container
  final BoxDecoration? backgroundDecoration;

  /// Callback when the page has been rendered
  final void Function(int pageNumber)? onPageRendered;

  /// How the page image should fit within its container
  final BoxFit fit;

  /// Optional annotation overlay widget to display on top of the PDF.
  /// When provided, both PDF and annotations are scaled together using FittedBox,
  /// ensuring consistent coordinate systems across different view modes.
  final Widget? annotationOverlay;

  /// Optional color filter applied to the page content only (not the background).
  final ColorFilter? colorFilter;

  @override
  State<CachedPdfPage> createState() => _CachedPdfPageState();
}

class _CachedPdfPageState extends State<CachedPdfPage> {
  final _cacheService = PdfPageCacheService.instance;
  CachedPageImage? _pageImage;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  @override
  void didUpdateWidget(CachedPdfPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.document.id != widget.document.id) {
      _loadPage();
    }
  }

  Future<void> _loadPage() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Check cache first
    final cached = _cacheService.getCachedPage(
      widget.document.id,
      widget.pageNumber,
    );

    if (cached != null) {
      if (mounted) {
        setState(() {
          _pageImage = cached;
          _isLoading = false;
        });
        widget.onPageRendered?.call(widget.pageNumber);
      }
      return;
    }

    // Render and cache the page
    try {
      final image = await _cacheService.renderAndCachePage(
        document: widget.document,
        pageNumber: widget.pageNumber,
      );

      if (mounted) {
        setState(() {
          _pageImage = image;
          _isLoading = false;
        });
        widget.onPageRendered?.call(widget.pageNumber);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.backgroundDecoration,
      child: Center(child: _buildContent()),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    if (_error != null) {
      return Text(context.l10n.errorPrefix(_error!));
    }

    if (_pageImage == null) {
      return Text(context.l10n.failedToRenderPage);
    }

    Widget image = Image.memory(
      _pageImage!.bytes,
      fit: widget.annotationOverlay == null ? widget.fit : BoxFit.fill,
    );
    if (widget.colorFilter != null) {
      image = ColorFiltered(colorFilter: widget.colorFilter!, child: image);
    }

    if (widget.annotationOverlay == null) {
      return image;
    }

    // With annotation overlay: use FittedBox to scale PDF and annotations together
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: _pageImage!.width.toDouble(),
        height: _pageImage!.height.toDouble(),
        child: Stack(
          fit: StackFit.expand,
          children: [image, widget.annotationOverlay!],
        ),
      ),
    );
  }
}
