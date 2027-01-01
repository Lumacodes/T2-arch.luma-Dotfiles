// ==========================================================================
// Firefox user.js — Pro Minimalist Programmer Setup (niri + DMS Dark Sage)
// ==========================================================================

// Enable custom CSS stylesheets & SVG context color tinting
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("svg.context-properties.content.enabled", true);

// Native dark mode + compact density + Wayland rounded corners
user_pref("browser.compactmode.show", true);
user_pref("browser.uidensity", 1);
user_pref("browser.tabs.inTitlebar", 1);
user_pref("browser.theme.toolbar-theme", 0);
user_pref("browser.theme.content-theme", 0);
user_pref("layout.css.prefers-color-scheme.content-override", 0);
user_pref("widget.gtk.rounded-bottom-corners.enabled", true);

// macOS-grade trackpad physics & overlay scrollbars
user_pref("apz.overscroll.enabled", true);
user_pref("widget.gtk.overlay-scrollbars.enabled", true);
user_pref("general.smoothScroll.msdPhysics.enabled", true);
user_pref("general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS", 12);
user_pref("general.smoothScroll.msdPhysics.motionBeginSpringConstant", 600);
user_pref("general.smoothScroll.msdPhysics.regularSpringConstant", 650);
user_pref("general.smoothScroll.msdPhysics.slowdownMinDeltaMS", 25);
user_pref("general.smoothScroll.msdPhysics.slowdownSpringConstant", 250);

// Native vertical tabs polish (keeps your expand-on-hover setup snappy)
user_pref("sidebar.animation.expand-on-hover.duration-ms", 110);

// Smooth GPU rendering on AMD Radeon Pro 5300M
user_pref("gfx.webrender.all", true);

// Clean URL bar & keyboard-first programmer ergonomics
user_pref("browser.urlbar.trimURLs", true);
user_pref("browser.urlbar.showSearchSuggestionsFirst", false);
user_pref("browser.urlbar.suggest.quicksuggest.sponsored", false);
user_pref("browser.urlbar.suggest.quicksuggest.nonsponsored", false);
user_pref("browser.ctrlTab.sortByRecentlyUsed", true);
user_pref("browser.tabs.insertAfterCurrent", true);
user_pref("browser.tabs.hoverPreview.enabled", true);
user_pref("browser.backspace_action", 2);
user_pref("accessibility.typeaheadfind", false);

// Strip visual noise, popups & telemetry clutter
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.feeds.system.topstories", false);
user_pref("browser.newtabpage.activity-stream.feeds.snippets", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.enabled", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.tabs.firefox-view", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.translations.automaticallyPopup", false);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("extensions.pocket.enabled", false);
user_pref("browser.warnOnQuitShortcut", false);
