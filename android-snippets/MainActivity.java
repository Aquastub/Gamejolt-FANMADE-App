package com.example.gamejoltwrapper;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import com.getcapacitor.BridgeActivity;

// Drop this file into android/app/src/main/java/com/example/gamejoltwrapper/
// (created automatically by `npx cap add android`, then overwrite it with this).
public class MainActivity extends BridgeActivity {

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // Injects www/injected-styles.css into the live site after each load
        // (mobile search-bar visibility fix — see SiteWebViewClient.java).
        this.bridge.getWebView().setWebViewClient(new SiteWebViewClient(this.bridge));
        // Cold start: app launched directly from a gamejolt.com link.
        handleIncomingUrl(getIntent());
    }

    @Override
    public void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        // App already running: browser handed off a gamejolt.com link to it.
        handleIncomingUrl(intent);
    }

    private void handleIncomingUrl(Intent intent) {
        if (intent == null || !Intent.ACTION_VIEW.equals(intent.getAction())) return;
        Uri uri = intent.getData();
        if (uri == null) return;

        String scheme = uri.getScheme();
        if (!"http".equals(scheme) && !"https".equals(scheme)) return;

        // Navigate the existing WebView to the exact page the user tapped,
        // instead of always resetting to the gamejolt.com homepage.
        this.bridge.getWebView().post(() -> this.bridge.getWebView().loadUrl(uri.toString()));
    }

    @Override
    public void onBackPressed() {
        // If the in-app WebView has navigation history (e.g. user drilled into
        // a game page, forum thread, etc.), go back within the site first.
        // Only fall through to closing the app when there's nowhere left to go.
        if (this.bridge.getWebView().canGoBack()) {
            this.bridge.getWebView().goBack();
        } else {
            super.onBackPressed();
        }
    }
}
