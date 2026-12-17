import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Lets the page step back inside the web view. The web view replaces
/// [goBack]; the default has no history.
class PaymentWebViewControls {
  /// Goes back one page in the web view's history. True when it did, false
  /// when it is already on the first page.
  Future<bool> Function() goBack = () async => false;
}

/// What a payment web view needs: the page to open, the navigation decision
/// and the hooks to the page around it. [allowNavigation] returns false for
/// the server's return_url and cancel_url (they are intercepted, never
/// loaded). [onLoadError] is called when the main page fails to load.
class PaymentWebViewSpec {
  const PaymentWebViewSpec({
    required this.approveUrl,
    required this.allowNavigation,
    required this.controls,
    required this.onLoadError,
  });

  final String approveUrl;
  final bool Function(String url) allowNavigation;
  final PaymentWebViewControls controls;
  final VoidCallback onLoadError;
}

/// The real payment page: a platform web view with a progress bar. Every
/// navigation is checked with [PaymentWebViewSpec.allowNavigation] first.
class PaymentWebView extends StatefulWidget {
  const PaymentWebView({required this.spec, super.key});

  final PaymentWebViewSpec spec;

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    widget.spec.controls.goBack = _goBack;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              widget.spec.allowNavigation(request.url)
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onProgress: (p) => setState(() => _progress = p),
          // Sub-resource errors (an image, a tracker) are not a failed page.
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? false) widget.spec.onLoadError();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.spec.approveUrl));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // No white flash before the first paint in dark mode.
    unawaited(
      _controller.setBackgroundColor(Theme.of(context).colorScheme.surface),
    );
  }

  Future<bool> _goBack() async {
    if (!await _controller.canGoBack()) return false;
    await _controller.goBack();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 4,
          child: _progress < 100
              ? LinearProgressIndicator(
                  value: _progress == 0 ? null : _progress / 100,
                  semanticsLabel: 'Loading payment page',
                )
              : null,
        ),
        Expanded(child: WebViewWidget(controller: _controller)),
      ],
    );
  }
}
