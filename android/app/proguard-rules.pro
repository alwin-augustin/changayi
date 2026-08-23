# R8 keep rules for Changayi release builds.
#
# Flutter's own engine/plugin code ships consumer rules; these cover the few
# reflective spots this app actually has. Start minimal — add rules only when
# a release-only crash points here (check /mapping/output.txt for what moved).

# flutter_local_notifications resolves notification model classes via
# reflection when deserializing scheduled-notification payloads (zonedSchedule
# with matchDateTimeComponents re-fires through AlarmManager). Stripping the
# models breaks daily notifications on release builds only.
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# The home widget provider is instantiated by the system launcher from the
# manifest; R8 keeps manifest-referenced entry points automatically, but the
# RemoteViews layout binding is reflective — belt and braces.
-keep class com.alchamentry.changayi.ChangayiWidgetProvider { *; }

# Room (pulled in by androidx.work via flutter_local_notifications) locates
# its generated *_Impl database classes by reflection at runtime. R8 full
# mode renames/strips them and the app crashes on startup with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase { *; }
-keep class * implements androidx.work.impl.WorkDatabase { *; }
