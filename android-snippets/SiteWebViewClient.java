package com.aquastub.gamejolt;

import android.webkit.WebView;
import com.getcapacitor.Bridge;
import com.getcapacitor.BridgeWebViewClient;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;

public class SiteWebViewClient extends BridgeWebViewClient {

    public SiteWebViewClient(Bridge bridge) {
        super(bridge);
    }

    @Override
    public void onPageFinished(WebView view, String url) {
        super.onPageFinished(view, url);

        String js = readJsAsset(view);
        if (js != null) {
            view.evaluateJavascript(js, null);
        }
    }

    private String readJsAsset(WebView view) {
        try (InputStream is = view.getContext().getAssets().open("public/injected.js");
             BufferedReader reader = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line).append('\n');
            }
            return sb.toString();
        } catch (IOException e) {
            return null;
        }
    }
}
