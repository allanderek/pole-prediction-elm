-- Update to the 'Premier League 2026-27' over/under competition, 2 December 2026.
--
-- Records our current view of the eleven open questions. Nothing new resolves.
-- Data rather than schema, kept here for the same reason as the file that created
-- the competition, sql/premier-league-2026-27-over-under.sql. The previous update was
-- sql/premier-league-2026-27-update-2026-10-22.sql.
--
-- current_probability is the probability, 0 to 100, that the question's outcome is
-- TRUE, which for these questions means OVER.
--
-- THE STATE OF THE SEASON. Twelve rounds complete and round 13 started, 121 matches
-- of 380. Coventry and Ipswich have played 13, everyone else 12. Table as of
-- 1 December (Sky Sports):
--
--      1 Arsenal 29      6 Brentford 20    11 Chelsea 16        16 Ipswich 12
--      2 Man City 23     7 Leeds 20        12 Newcastle 16      17 Fulham 11
--      3 Brighton 22     8 Tottenham 18    13 Aston Villa 15    18 Sunderland 9
--      4 Liverpool 22    9 Hull 17         14 Coventry 15       19 Man Utd 8
--      5 Bournemouth 21 10 Everton 17      15 Nottm Forest 12   20 Crystal Palace 7
--
-- HOW THE NUMBERS WERE ARRIVED AT. A simulation of the remaining 259 matches, 20,000
-- times over, with Poisson goals from team strengths: goals for and against so far,
-- shrunk towards the league average, times a reputation prior, perturbed in each
-- simulated season. Opponents are drawn at random rather than from the real fixture
-- list. The simulation covers questions 1 to 5, 7 and 11. The model's scoring
-- runs a little hot, so its goals figure and its 4th-place points are shaded down.
-- Questions 6, 8, 10 and 12 are set by judgement.

BEGIN TRANSACTION;

update over_under_questions
set current_probability = case
    -- Hull 9th on 17, Coventry 14th on 15, Ipswich 16th on 12, all above the drop.
    -- Combined with five clubs below them, including Man Utd and Palace, all three
    -- going down looks very unlikely. The simulation gives over 99.
    when text like 'Promoted teams staying up%' then 98

    -- Only three in the top six now: Arsenal, City and Liverpool. Tottenham are 8th,
    -- Chelsea 11th after three straight defeats, Man Utd 19th. Two of them have to get
    -- in with no current member dropping out. The simulation gives 4.
    when text like 'Greedy six in the top six%' then 5

    -- 18th is Sunderland on 9 from 12, on course for about 28, and the four clubs
    -- around them, Forest, Ipswich and Fulham included, are on 11 or 12. The
    -- simulation gives 22. Shaded up a little because Man Utd and Palace, the bottom
    -- two, have changed managers and should pull clear of the bottom, pushing the cut
    -- up.
    when text like 'Highest relegated points total%' then 25

    -- Arsenal have 29 from 12, a pace of 92, and lead by six. They need 56 from 26,
    -- 2.15 a game, to get past the line, or somebody else has to. The simulation gives
    -- 63.
    when text like 'Champions'' final points total%' then 62

    -- 338 in 121, 2.79 a game. The line needs 753 from the remaining 259, 2.91 a game,
    -- so the season has fallen behind since October, when it was just on course.
    when text like 'Total goals in the 380%' then 35

    -- Haaland has 10 from 12 but only 2 in the last five rounds. He needs 17 more from
    -- 26, 0.65 a game, which is under his usual rate, but leaves little room for
    -- injury. Isak is next on 7, and would need 20 from here.
    when text like 'Golden Boot winner''s goals%' then 50

    -- Fourth is on 22 from 12, a pace of 70, right on the line, with Brighton,
    -- Liverpool, Bournemouth, Brentford and Leeds within two points of each other.
    -- The simulation gives 58, shaded down for its scoring running hot.
    when text like 'Points of the team finishing 4th%' then 45

    -- Two so far, Carrick at Man Utd and Sage at Palace, both on 12 November. Seven
    -- more are needed by the end of the season. Xabi Alonso at Chelsea is said to be
    -- under real pressure, with Le Bris, Emery and Arbeloa mentioned too, but seven is
    -- a busy season's worth on its own.
    when text like 'Permanent managerial departures%' then 12

    -- Raya and Verbruggen have 7 each from 12, Kinsky 6. Either of the first two needs
    -- 8 from the remaining 26 to get past the line.
    when text like 'Golden Glove winner''s clean sheets%' then 90

    -- 44 points between them from 38 games. 88.5 needs 45 more from 76, 0.59 a game,
    -- half the rate they have managed so far. The simulation gives 96.
    when text like 'Combined points of the three promoted%' then 96

    -- Still nothing concrete. Man Utd are reported to be backing Pochettino in
    -- January, but by how much is disputed, and they may sell too. Stays at even.
    when text like 'Net spend across the January window%' then 50

    else current_probability
end
where competition = (select id from over_under_competitions where name = 'Premier League 2026-27')
  and outcome is null
;

COMMIT;
