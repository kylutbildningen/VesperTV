// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

/// The alpha build installed beside VesperTV for the alpha testers (owner,
/// 2026-12-04): app id com.nox.nox_iptv.alpha, its own data, name, icon and
/// link scheme. Built with
/// `--android-project-arg=vesperAlpha=true --dart-define=VESPER_ALPHA=true`.
/// It never offers the regular app's updates (they would install the other
/// app); new alpha builds come through the alpha group.
const bool kAlphaBuild = bool.fromEnvironment('VESPER_ALPHA');

/// The name the app shows for itself: "VesperTV Alpha" in the alpha build.
const String kAppDisplayName =
    kGmBuild ? 'Vesper GM' : (kAlphaBuild ? 'VesperTV Alpha' : 'VesperTV');

/// Vesper GM: the fork installed beside VesperTV (app id com.nox.nox_iptv.gm,
/// own data, name and link scheme). Built with
/// `--android-project-arg=vesperGm=true --dart-define=VESPER_GM=true`.
/// It never offers upstream's updates and never fetches from vespertv.app.
const bool kGmBuild = bool.fromEnvironment('VESPER_GM');

/// Builds that live beside the regular app: no upstream updater.
const bool kSideBuild = kAlphaBuild || kGmBuild;

/// The app's own link scheme and Android app id.
const String kLinkScheme =
    kGmBuild ? 'vespertv-gm' : (kAlphaBuild ? 'vespertv-alpha' : 'vespertv');
const String kAndroidAppId = kGmBuild
    ? 'com.nox.nox_iptv.gm'
    : (kAlphaBuild ? 'com.nox.nox_iptv.alpha' : 'com.nox.nox_iptv');
