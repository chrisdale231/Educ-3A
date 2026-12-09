# Sessions 2, 4, 5, and 6 content manifest

The source for these sessions is the user's pasted master prompt. The English, Tagalog, and Bisaya question stems and choices in each `source_questions.dart` preserve that source's wording and order. The Session 4–6 BEGIN text in `source_concepts.dart` is extracted from the source Activity/Step 1 columns. Session 2 BEGIN retains its existing nine-page implementation.

The following text is **developer-authored supplemental content**, because the source does not supply complete localized learner UI: stage labels and navigation, lab controls and instructions, prediction/result feedback, validation messages, saved-trial labels, quiz feedback, completion copy, and the Session 4–6 BEGIN page divisions. These need client language review before release. The lab is an interactive model based on entered mass, material volume, fluid density, and (for a hollow boat) an explicitly stated 2.5× envelope-volume assumption; it is not a physical measurement device. Session 2 now has its own simulated cylinder and overflow instrument, ruler formula, drag-to-place specimen, settling delay, zoom, observation log, and ten-step ACTUALIZE flow. Its simulated cube side (3 cm), cylinder radius/height (1.5 cm/4 cm), sphere radius (1.5 cm), stone (45 cm³), key (12 cm³), and partly submerged block (60 cm³ at 60% immersion) are developer-authored demonstration values, not measurements supplied by the source; they need client review. A tap-based place control is provided for accessibility.

Source discrepancies needing client review:

- Session 2 completion examples say Session 1 and Session 3/4, and the reward examples disagree on three versus five stars. The app uses the actual session number and leaves stars unawarded until a rule is provided.
- Session 2 Tagalog/Bisaya EVOKE, ACTUALIZE, and NAVIGATE columns are blank. The app supplies translations for its interactive controls.
- Session 2's illustrated cube and sphere values are dimensionally ambiguous in the source. The simulated specimens use separately labeled, physically consistent demonstration dimensions. The model treats 1 cm³ as 1 mL of displacement.
- Session 4 water density is printed once with `g/m³`, whereas the numerical example requires `g/cm³`. The model uses `1.00 g/cm³`.
- Session 4–6 CONQUER answers are candidate keys inferred from the source text; they require approval before final release.
- Session 5 Bisaya CONQUER Q2 states that the solid clay ball floats where the English says it sinks; Bisaya Q4 also has a different stem. Both source wordings remain intact in the question data.
- The source does not define a star award threshold. No threshold or star count is invented.

No schema migration is required. Quiz and game attempts use the existing SQLite tables and sync queue; simulation observations are stored locally in SharedPreferences and queued as `simulation_attempt` events when the database is ready. Local trial history is not restored from the server on another device with the current contract.

Remaining implementation gaps against the full design brief: Sessions 4–6 use a shared numeric tank model rather than their full pictured instrument/scene interactions; Session 5's hollow-boat envelope multiplier is a stated modeling assumption awaiting client review; Session 6's five-task planner is present, but its written procedure is stored without rubric scoring; CONQUER uses question-by-question play and score feedback but still lacks the source's custom animations for each scenario. These should be completed and device-tested before treating the four sessions as release-ready.
