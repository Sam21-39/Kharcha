# TabBar

Tab bar: a floating Liquid Glass capsule with four destinations, and the add button beside it.

- Tabs: Home, Activity, Insights, Settings. Selected tab: `accent` icon and label on an `accent-soft` capsule; others `ink`. Labels 10pt medium.
- The bar is inset 16px from the sides and sits above the home indicator; it never minimises on scroll.
- Glass: `glass-fill`, 24px blur, `glass-highlight` top edge, `glass-edge` outline, `shadow-glass`. Solid `surface` when Reduce Transparency is on.
- Flutter: a custom `Stack` dock over the content (`CupertinoTabScaffold` draws the old flat bar).
