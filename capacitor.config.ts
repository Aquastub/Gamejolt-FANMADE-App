import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.aquastub.gamejolt',
  appName: 'Gamejolt',
  webDir: 'www',
  // Instead of bundling web assets, point the native WebView straight at the
  // live site. This is the standard "wrapper app" pattern in Capacitor: the
  // shell is native, but all content is fetched live from gamejolt.com.
  server: {
    url: 'https://gamejolt.com',
    cleartext: false,
    // Domains the WebView is allowed to navigate to without kicking the user
    // out to an external browser (site itself, CDN/media, OAuth login flows,
    // and payment/checkout redirects GameJolt uses).
    allowNavigation: [
      'gamejolt.com',
      '*.gamejolt.com',
      'gamejolt.net',
      '*.gamejolt.net',
      'accounts.google.com',
      'accounts.google.com.br',
      '*.google.com',
      'twitter.com',
      'x.com',
      'discord.com',
      '*.discord.com',
      'github.com',
      'checkout.stripe.com',
      '*.stripe.com',
      'accounts.youtube.com'
    ]
  },
  android: {
    allowMixedContent: false
  },
  ios: {
    contentInset: 'automatic'
  },
  plugins: {
    SplashScreen: {
      launchShowDuration: 800,
      backgroundColor: '#0f1414',
      androidSplashResourceName: 'splash',
      showSpinner: false
    },
    StatusBar: {
      style: 'DARK',
      backgroundColor: '#0f1414'
    }
  }
};

export default config;
