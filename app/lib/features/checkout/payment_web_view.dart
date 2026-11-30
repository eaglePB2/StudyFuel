import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// What a payment web view needs: the page to open and the navigation
/// decision. [allowNavigation] returns false for the server's return_url and
/// cancel_url (they are intercepted, never loaded).
class PaymentWebViewSpec {
  const PaymentWebViewSpec({
    required this.approveUrl,
    required this.allowNavigation,
  });

  final String approveUrl;
  final bool Function(String url) allowNavigation;
}

/// The real PayPal page: a platform web view with a progress bar. Every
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
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              widget.spec.allowNavigation(request.url)
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onProgress: (p) => setState(() => _progress = p),
        ),
      )
      ..loadRequest(Uri.parse(widget.spec.approveUrl));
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
                  semanticsLabel: 'Loading PayPal',
                )
              : null,
        ),
        Expanded(child: WebViewWidget(controller: _controller)),
      ],
    );
  }
}
