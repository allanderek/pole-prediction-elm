-- Update to the 'Premier League 2026-27' over/under competition, 22 October 2026.
--
-- Resolves question 9 and records our current view of the other eleven, so that the
-- leaderboard shows a running score rather than everybody tied. Data rather than
-- schema, kept here for the same reason as the file that created the competition,
-- sql/premier-league-2026-27-over-under.sql.
--
-- current_probability is the probability, 0 to 100, that the question's outcome is
-- TRUE, which for these questions means OVER. The deadline was 21 August, so these
-- are visible as soon as they are set.
--
-- THE STATE OF THE SEASON. Seven rounds played, 70 matches of 380, to 19 October.
--
--      1 Man City 21     6 Brentford 10    11 Newcastle 8       16 Tottenham 6
--      2 Arsenal 18      7 Leeds 10        12 Aston Villa 8     17 Coventry 6
--      3 Brighton 16     8 Everton 10      13 Man Utd 7         18 Fulham 5
--      4 Chelsea 13      9 Hull 9          14 Crystal Palace 7  19 Nottm Forest 5
--      5 Liverpool 12   10 Ipswich 9       15 Bournemouth 6     20 Sunderland 4
--
-- HOW THE NUMBERS WERE ARRIVED AT. A simulation of the remaining 310 matches, 40,000
-- times over, with Poisson goals from team strengths. The strengths start from a
-- reputation prior and are updated on each club's goal difference so far, then
-- perturbed in each simulated season so that our uncertainty about how good each
-- team is carries through. It was run twice, the second time with harsher priors on
-- the promoted clubs and Sunderland and less weight on goal difference, because
-- seven games are few and Brighton's +18 leans on a couple of big wins. Where the
-- two runs differ the figure sits between them.
--
-- The simulation covers questions 1 to 7, 10 and 11. Questions 8 and 12 are about
-- off-the-field events, and are set by judgement instead.

BEGIN TRANSACTION;

-- Question 9, days from the opening match to the first permanent manager leaving,
-- over/under 52.5. The season opened at 19:00Z on 21 August, so the line fell at
-- 07:00Z on 13 October, and no Premier League manager had left by then; every change
-- on record was made during the summer. Still none by 22 October, with Pierre Sage
-- at Palace and Michael Carrick at Man Utd the names most mentioned. That settles it
-- OVER: whenever the first departure comes, it is now more than 52.5 days in.
--
-- current_probability is deliberately left null rather than set to 100. Once outcome
-- is set the scoring uses it and ignores current_probability, so setting both would
-- only create a second place for the same fact to be wrong in.
update over_under_questions
set outcome = 1,
    resolved_at = '2026-10-13T07:00:00Z'
where competition = (select id from over_under_competitions where name = 'Premier League 2026-27')
  and text like 'Days from the opening match%'
;

-- The remaining eleven. Matching on the text rather than on the id keeps this
-- readable and keeps it correct whatever ids the competition happened to get.
update over_under_questions
set current_probability = case
    -- Hull 9th and Ipswich 10th, both on nine points, with Coventry 17th on six. All
    -- three are ahead of Sunderland, and the simulation has Hull staying up 62 to 77%
    -- of the time and Ipswich 57 to 69%. All three going down is the only way under.
    when text like 'Promoted teams staying up%' then 95

    -- Four in the top six now: City, Arsenal, Chelsea and Liverpool, with Brighton
    -- third. A fifth needs Man Utd (13th) or Spurs (16th) to climb in while none of the
    -- four drops out, and Brighton look a stronger side than either. 12 and 14%.
    when text like 'Greedy six in the top six%' then 14

    -- The 18th-placed club's total. The last few seasons ran in the mid-twenties, but
    -- those had promoted sides adrift by Christmas, and this season's bottom half is
    -- bunched, with only four points between 10th and 20th. The simulation puts the
    -- median at 34 or 35. 58 and 71%, shaded towards the lower run.
    when text like 'Highest relegated points total%' then 60

    -- Man City have won all seven. The simulation makes them champions in more than
    -- half its seasons and puts the champions' median on 87. 65 and 66%, shaded down a
    -- touch for a new manager and a title race that still has 31 rounds to run.
    when text like 'Champions'' final points total%' then 63

    -- 203 in 70 matches, 2.9 a game. The line needs 888 from the remaining 310, which
    -- is 2.86 a game, so the season is on course by a very thin margin. 61 and 66%,
    -- shaded down because scoring has been lower than that in some recent seasons.
    when text like 'Total goals in the 380%' then 60

    -- Fourth is Chelsea on 13 for now. The simulation's median for fourth is 68 or 69,
    -- in line with the last few seasons, so the line is a couple of points above it.
    -- 30 and 32%.
    when text like 'Points of the team finishing 4th%' then 30

    -- Recent seasons have ranged from about four in-season departures (2023-24) to
    -- well into double figures (2022-23), and this one is slower than usual: nine weeks
    -- in and nobody has gone, where last season had lost Nuno, Potter and Postecoglou
    -- by now. Seven months remain. Nine more is possible with
    -- Palace, Man Utd, Fulham and Hull all being mentioned, but it needs a busy winter.
    when text like 'Permanent managerial departures%' then 25

    -- Bart Verbruggen has five in seven for Brighton, David Raya four for Arsenal. The
    -- simulation puts the winner's median at 17, and the winner has needed 15 or more
    -- in most recent seasons. The simulation's 88% rests on how often strong defences
    -- keep clean sheets in a Poisson model, so it is shaded down a little.
    when text like 'Golden Glove winner''s clean sheets%' then 80

    -- 24 points from 21 games between them, 1.14 a game. 88.5 needs 65 more from 93,
    -- 0.70 a game, which is about what recent promoted sides have managed. They are
    -- on course comfortably, but promoted clubs often fade in the winter. 92 and 99%,
    -- and the harsher run is the one to believe.
    when text like 'Combined points of the three promoted%' then 90

    -- Haaland has eight in seven and has scored in five straight league games. At a
    -- shrunk rate of 0.75 a game, with time lost to injury, he finishes on a median of
    -- 27, right on the line, so it is close to even whether he gets past it. Anyone
    -- else needs 22 or more from here, which adds a few percent, and an injury to
    -- Haaland takes some of that back. The simulation gives 55.
    when text like 'Golden Boot winner''s goals%' then 55

    -- Nothing is known about January yet, so this stays where the line was set, at
    -- even. Poor starts at Tottenham and Man Utd might hint at spending there, but
    -- Tottenham spent heavily in the summer and have little room left.
    when text like 'Net spend across the January window%' then 50

    else current_probability
end
where competition = (select id from over_under_competitions where name = 'Premier League 2026-27')
  and text not like 'Days from the opening match%'
;

COMMIT;
