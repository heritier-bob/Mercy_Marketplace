package com.mercy.mercymarketplace;

import android.os.Bundle; // Ajout de l'import
import androidx.activity.EdgeToEdge; // Ajout de l'import
import io.flutter.embedding.android.FlutterFragmentActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin;
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin.NativeAdFactory;

public class MainActivity extends FlutterFragmentActivity {

    @java.lang.Override
    protected void onCreate(Bundle savedInstanceState) {
        EdgeToEdge.enable(this); // Active l'affichage bord à bord
        super.onCreate(savedInstanceState);
    }

    @java.lang.Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        final NativeAdFactory factory = new NativeAdFactoryExample(getLayoutInflater());
        GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "adFactoryExample", factory);
    }

    @java.lang.Override
    public void cleanUpFlutterEngine(FlutterEngine flutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "adFactoryExample");
    }
}