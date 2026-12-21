import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.aquastub.github',
  appName: 'GitHub',
  webDir: 'www',
  // Native Capacitor shell loading GitHub's live mobile website.
  server: {
    url: 'https://github.com',
    cleartext: false,
    allowNavigation: [
      'github.com',
      '*.github.com',
      'githubusercontent.com',
      '*.githubusercontent.com',
      'githubassets.com',
      '*.githubassets.com',
      'github.dev',
      '*.github.dev',
      'github.io',
      '*.github.io',
      'githubstatus.com',
      'accounts.google.com'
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
      backgroundColor: '#0d1117',
      androidSplashResourceName: 'splash',
      showSpinner: false
    },
    StatusBar: {
      style: 'LIGHT',
      backgroundColor: '#0d1117'
    }
  }
};

export default config;
