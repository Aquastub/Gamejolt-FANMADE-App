package com.aquastub.github;

import com.getcapacitor.Bridge;
import com.getcapacitor.BridgeWebViewClient;

/**
 * Keeps Capacitor's normal navigation and bridge handling.
 * GitHub's own responsive interface is used without injected page scripts.
 */
public class SiteWebViewClient extends BridgeWebViewClient {
    public SiteWebViewClient(Bridge bridge) {
        super(bridge);
    }
}
