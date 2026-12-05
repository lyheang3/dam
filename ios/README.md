# Damnaer native MVP

Open `Damnaer.xcodeproj` in Xcode and run the **Damnaer** scheme on an iPhone simulator. The app works locally with sample prices and durations.

1. Leave Culture selected and tap **Plan my trip** with a $30 cap. The estimate is $22.50 and 4h 15m.
2. Edit the cap to $10 and tap **Update plan**. The estimate becomes $8 and 3h 45m. The craft gallery replaces the workshop while Culture and the five-hour limit stay selected.
3. A $0 cap shows a no-fit message. Restore the cap to $30 or relaunch for the live demo.

The `DamnaerUITests` target tests all three states. If you change `project.yml`, regenerate the Xcode project with `xcodegen generate --spec project.yml`.

Use **Discover** to browse sample cafés, food, and sights. It shows the money and time left on the plan. Open the $10 Culture plan, then add Riverside Iced Coffee to reach $10 and 4h 10m. The app offers at most one extra stop per itinerary so travelers can decide quickly.
