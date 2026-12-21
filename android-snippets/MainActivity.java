package com.aquastub.github;

import android.app.DownloadManager;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Environment;
import android.webkit.CookieManager;
import android.webkit.URLUtil;
import android.webkit.WebView;
import android.widget.Toast;

import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        WebView webView = this.bridge.getWebView();
        webView.setWebViewClient(new SiteWebViewClient(this.bridge));
        configureDownloads(webView);
        handleIncomingUrl(getIntent());
    }

    private void configureDownloads(WebView webView) {
        webView.setDownloadListener((url, userAgent, contentDisposition, mimeType, contentLength) -> {
            Uri uri = Uri.parse(url);
            String scheme = uri.getScheme();
            if (!"http".equalsIgnoreCase(scheme) && !"https".equalsIgnoreCase(scheme)) {
                Toast.makeText(this, "This download type is not supported.", Toast.LENGTH_LONG).show();
                return;
            }

            String fileName = URLUtil.guessFileName(url, contentDisposition, mimeType);
            fileName = fileName.replaceAll("[\\\\/:*?\"<>|\\r\\n]", "_").trim();
            if (fileName.isEmpty() || ".".equals(fileName) || "..".equals(fileName)) {
                fileName = "github-download";
            }

            try {
                DownloadManager.Request request = new DownloadManager.Request(uri);
                request.setTitle(fileName);
                request.setDescription("Downloading from GitHub");
                request.setMimeType(mimeType != null ? mimeType : "application/octet-stream");
                request.setNotificationVisibility(
                    DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED
                );
                request.setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName);
                request.setAllowedOverMetered(true);
                request.setAllowedOverRoaming(false);

                // Forward the WebView session for private repository/release downloads.
                String cookies = CookieManager.getInstance().getCookie(url);
                if (cookies != null && !cookies.isEmpty()) {
                    request.addRequestHeader("Cookie", cookies);
                }
                if (userAgent != null && !userAgent.isEmpty()) {
                    request.addRequestHeader("User-Agent", userAgent);
                }
                String referer = webView.getUrl();
                if (referer != null && (referer.startsWith("https://") || referer.startsWith("http://"))) {
                    request.addRequestHeader("Referer", referer);
                }

                DownloadManager manager = (DownloadManager) getSystemService(Context.DOWNLOAD_SERVICE);
                if (manager == null) {
                    throw new IllegalStateException("Android Download Manager is unavailable.");
                }
                manager.enqueue(request);
                Toast.makeText(this, "Download started. Saving to Downloads.", Toast.LENGTH_LONG).show();
            } catch (Exception error) {
                Toast.makeText(this, "Couldn't start the download: " + error.getMessage(), Toast.LENGTH_LONG).show();
            }
        });
    }

    @Override
    public void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        handleIncomingUrl(intent);
    }

    private void handleIncomingUrl(Intent intent) {
        if (intent == null || !Intent.ACTION_VIEW.equals(intent.getAction())) return;
        Uri uri = intent.getData();
        if (uri == null) return;

        String scheme = uri.getScheme();
        if (!"http".equals(scheme) && !"https".equals(scheme)) return;
        String host = uri.getHost();
        if (host == null || !(host.equals("github.com") || host.equals("www.github.com") ||
                host.equals("gist.github.com"))) return;

        this.bridge.getWebView().post(() -> this.bridge.getWebView().loadUrl(uri.toString()));
    }

    @Override
    public void onBackPressed() {
        if (this.bridge.getWebView().canGoBack()) {
            this.bridge.getWebView().goBack();
        } else {
            super.onBackPressed();
        }
    }
}
