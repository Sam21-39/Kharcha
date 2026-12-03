# SummaryCard

Summary card: the first thing on Home, answering "how much can we still spend this month?".

- The hero number is **Left to spend** = month budget − spent (savings excluded), in `amount-lg`.
- Progress bar in `accent`; at 85% it turns `warning` and the status reads "Almost there"; past 100% `negative` and "Over by ₹X". Status always carries an icon and words, never colour alone.
- Three stats below: OK per day (left ÷ days remaining), Income, Saved (SIP/FD/RD).
- Amounts use Indian grouping (₹1,49,000) and tabular figures.
