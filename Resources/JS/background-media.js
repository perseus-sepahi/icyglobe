/*
 * IcyGlobe — video that keeps going when you leave the app (iPhone and iPad).
 *
 * WebKit pauses a page's video when the app goes to the background or the
 * screen locks. Safari gets Picture in Picture from the system for this; an app
 * built on WKWebView does not. The app calls into this script instead:
 *
 *   leaving the app  -> pictureInPicture(): the playing video moves to the
 *                       small floating window (which WebKit lets keep playing)
 *   back in the app  -> returnInline(): a video we moved goes back in the page
 *   app in background -> keepPlaying(): if WebKit then pauses the video (the
 *                       screen locked), it is started again, so its sound goes on
 *
 * The app's calls run as a user gesture, which Picture in Picture requires.
 *
 * Runs in the isolated "IcyWeasel" content world in every frame (embedded
 * players live in iframes): media events are shared with the page, but nothing
 * defined here, including the message handler, is visible to it.
 */
(function () {
  "use strict";
  if (window.__icyGlobeMedia) return;

  var handler = window.webkit && window.webkit.messageHandlers &&
                window.webkit.messageHandlers.icyGlobeMedia;
  var current = null;          // the video most recently started
  var movedToPiP = null;       // a video this script put in Picture in Picture
  var leaving = null;          // the video playing as the app left the screen
  var leavingAt = 0;           // when the app said so
  var leavingPausedAt = 0;     // when WebKit paused it

  function isPlaying(v) {
    return v && !v.paused && !v.ended && v.readyState > 1;
  }

  function hasSound(v) {
    return !v.muted && v.volume > 0;
  }

  // A video worth carrying out of the app: playing, with sound, and big enough
  // to be what you are watching rather than a muted background loop.
  function watchedVideo() {
    if (isPlaying(current) && hasSound(current) && current.isConnected) return current;
    var all = document.querySelectorAll("video");
    for (var i = 0; i < all.length; i++) {
      if (isPlaying(all[i]) && hasSound(all[i]) && all[i].offsetWidth >= 120) return all[i];
    }
    return null;
  }

  var reported = false;
  function report() {
    var playing = watchedVideo() !== null;
    if (playing === reported || !handler) return;
    reported = playing;
    try { handler.postMessage({ playing: playing }); } catch (e) {}
  }

  document.addEventListener("play", function (e) {
    if (e.target instanceof HTMLVideoElement) current = e.target;
    report();
  }, true);
  ["playing", "pause", "ended", "volumechange", "emptied"].forEach(function (name) {
    document.addEventListener(name, report, true);
  });

  // When the app starts to leave the screen it marks the playing video. If
  // WebKit then pauses it, the time is noted; once the app is really in the
  // background (not just under Control Center) it asks for that video back.
  document.addEventListener("pause", function (e) {
    if (e.target === leaving && !e.target.ended) leavingPausedAt = Date.now();
  }, true);

  window.__icyGlobeMedia = {
    pictureInPicture: function () {
      var v = watchedVideo();
      if (!v) return false;
      // Full screen video floats by itself when the app leaves: iOS does it.
      if (v.webkitPresentationMode !== "inline") return false;
      if (!v.webkitSupportsPresentationMode || !v.webkitSupportsPresentationMode("picture-in-picture")) return false;
      if (v.disablePictureInPicture) return false;
      v.webkitSetPresentationMode("picture-in-picture");
      movedToPiP = v;
      return true;
    },
    returnInline: function () {
      var v = movedToPiP;
      if (!v) return true;
      if (v.webkitPresentationMode === "inline") { movedToPiP = null; return true; }
      v.webkitSetPresentationMode("inline");
      return false;
    },
    // The app is starting to leave the screen.
    markLeaving: function () {
      // Locking the screen can make the app inactive, active and inactive
      // again within a moment; keep the mark from the first time.
      var v = watchedVideo();
      if (v) { leaving = v; leavingAt = Date.now(); leavingPausedAt = 0; }
      return leaving !== null && Date.now() - leavingAt < 3000;
    },
    // The app is in the background: WebKit paused the video as it left, so
    // start it again. Playing in the background is allowed; only its sound
    // is heard.
    resumeAfterLeaving: function () {
      var v = leaving;
      leaving = null;
      if (!v || !v.paused || v.ended || !leavingPausedAt || Date.now() - leavingPausedAt > 5000 ||
          Date.now() - leavingAt > 10000) return false;
      var p = v.play();
      if (p && p.catch) p.catch(function () {});
      return true;
    }
  };
})();
