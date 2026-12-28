/// Repositories over the Supabase backend. The only package that may import
/// Supabase.
library;

export 'src/alerts/supabase_alerts_repository.dart';
export 'src/auth/session_store.dart';
export 'src/auth/supabase_auth_repository.dart' show SupabaseAuthRepository;
export 'src/backend_config.dart';
export 'src/config/supabase_config_repository.dart';
export 'src/devices/supabase_devices_repository.dart';
export 'src/economy/supabase_rewards_repository.dart';
export 'src/economy/supabase_store_repository.dart';
export 'src/history/supabase_history_repository.dart';
export 'src/local/local_database.dart' show LocalDatabase;
export 'src/local/settings_store.dart';
export 'src/nearby/close/bluetooth_finder.dart';
export 'src/nearby/close/close_radio.dart';
export 'src/nearby/local_network.dart';
export 'src/nearby/nearby_radio.dart';
export 'src/nearby/radio_transport.dart';
export 'src/nearby/wifi_transport.dart';
export 'src/profile/supabase_profile_repository.dart';
export 'src/progress/supabase_daily_shot_repository.dart';
export 'src/progress/supabase_progress_repository.dart';
export 'src/progress/supabase_training_repository.dart';
export 'src/remote/backend.dart';
export 'src/remote/server_clock.dart';
export 'src/rooms/live/supabase_room_channels.dart';
export 'src/rooms/supabase_game_moves.dart';
export 'src/rooms/supabase_matchmaking_repository.dart';
export 'src/rooms/supabase_ongoing_repository.dart';
export 'src/rooms/supabase_rooms_repository.dart';
export 'src/rooms/supabase_voice_servers_repository.dart';
export 'src/seasons/supabase_seasons_repository.dart';
export 'src/social/supabase_clubs_repository.dart';
export 'src/social/supabase_friends_repository.dart';
export 'src/social/supabase_notifications_repository.dart';
export 'src/social/supabase_online_repository.dart'
    show SupabaseOnlineRepository;
export 'src/support/supabase_support_repository.dart';
export 'src/sync/local_copies.dart' show LocalCopies;
export 'src/sync/local_outbox.dart';
export 'src/sync/player_sync.dart';
export 'src/sync/sync_engine.dart';
export 'src/tournaments/supabase_tournaments_repository.dart';
export 'src/tournaments/supabase_weekly_cups_repository.dart';
