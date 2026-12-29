// No preference means the user never chose one; "" is their choice of "Any Language".
ApiClient.getUser(ApiClient.getCurrentUserId()).then((user) => {
  const config = user.Configuration;
  if (config.AudioLanguagePreference == null) {
    config.AudioLanguagePreference = "OriginalLanguage";
    // When true, Jellyfin plays the track flagged default, whatever its language.
    config.PlayDefaultAudioTrack = false;
    ApiClient.updateUserConfiguration(user.Id, config);
  }
});
