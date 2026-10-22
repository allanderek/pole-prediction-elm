-- Update to the 'Champions League 2026-27 league phase' over/under competition,
-- 22 October 2026.
--
-- Records our current view of all ten questions, so that the leaderboard shows a
-- running score rather than everybody tied. Nothing resolves yet; every question
-- waits for matchday 8 on 27 January. Data rather than schema, kept here for the same
-- reason as the file that created the competition,
-- sql/champions-league-2026-27-over-under.sql.
--
-- current_probability is the probability, 0 to 100, that the question's outcome is
-- TRUE, which for these questions means OVER. The deadline was 8 September, so these
-- are visible as soon as they are set.
--
-- THE STATE OF THE LEAGUE PHASE. Three matchdays of eight played, 54 matches of 144.
--
--      1 Paris 9         10 Man City 6       19 Villarreal 3     28 Bodø/Glimt 3
--      2 Aston Villa 9   11 Club Brugge 6    20 Inter 3          29 AEK Athens 3
--      3 Liverpool 9     12 Sporting CP 6    21 Man Utd 3        30 RB Leipzig 3
--      4 Real Madrid 9   13 Dortmund 6       22 Napoli 3         31 Fenerbahçe 2
--      5 Real Betis 9    14 Bayern 5         23 Galatasaray 3    32 Slavia Prague 1
--      6 Stuttgart 7     15 Roma 4           24 LASK 3           33 Viking 1
--      7 Arsenal 7       16 Atleti 4         25 Sabah 3          34 Porto 0
--      8 Barcelona 6     17 Shakhtar 4       26 Feyenoord 3      35 Lille 0
--      9 Como 6          18 PSV 4            27 Lens 3           36 Slovan 0
--
-- HOW THE NUMBERS WERE ARRIVED AT. A simulation of the remaining 90 fixtures, 40,000
-- times over, with Poisson goals from team strengths. The strengths start from a
-- reputation prior and are fitted to the 54 results so far, then perturbed in each
-- simulated season so that our uncertainty about how good each team is carries
-- through. The table is ordered on points, then goal difference, then goals scored.
-- The simulation's figure is used directly unless a comment below says otherwise.

BEGIN TRANSACTION;

-- Matching on the text rather than on the id keeps this readable and keeps it
-- correct whatever ids the competition happened to get.
update over_under_questions
set current_probability = case
    -- 7th on seven points, drawn 2-2 in Munich. Still to play Slavia away, Dortmund
    -- and Real Madrid at home, Betis away and Sabah at home. The simulation rates them
    -- second only to Paris, and still puts the median finish at exactly 5th, because
    -- five clubs already have a perfect nine. A coin flip.
    when text like 'Arsenal''s league-phase%' then 50

    -- 10th on six points, the loss being 2-4 at home to Paris. Still to play Leipzig
    -- away, Napoli at home, Barcelona and Lens away, Sporting at home. Barcelona away is
    -- the hard one. The median finish lands exactly on the line.
    when text like 'Manchester City''s league-phase%' then 50

    -- A perfect nine, though they conceded seven doing it. Fenerbahçe and Club Brugge
    -- away, Porto at home, Inter away, Lens at home. The two slips it would take to
    -- push them below 9th look unlikely with that run.
    when text like 'Liverpool''s league-phase%' then 10

    -- 21st on three points, after a 4-0 opening win then 0-2 at Atleti and 1-4 at Como.
    -- Roma at home, Sporting away, Leipzig and Bayern at home, Villarreal away. The
    -- median finish is 22nd. The simulation gives 74, shaded slightly because the
    -- fixtures are kinder than the form.
    when text like 'Manchester United''s league-phase%' then 72

    -- A perfect nine with twelve scored, including 6-0 against Fenerbahçe. Nine points
    -- is already about what 24th place finishes on, so one more point from Barcelona,
    -- Galatasaray, Paris, Dortmund and Slavia almost certainly settles it. The
    -- simulation gives 2; rounded up for what the model cannot see.
    when text like 'Aston Villa''s league-phase%' then 3

    -- 16 in both previous seasons, and the simulation's median is 16 again, with 15 and
    -- 16 taking most of the weight between them. Five clubs on a perfect nine pull the
    -- top of the table up, so it leans slightly over.
    when text like 'Points of the team finishing eighth%' then 58

    -- 11 then 9 in the previous seasons. The simulation makes 9 the most likely result,
    -- over half the weight, and 10 or more about 28%. Twelve clubs are on three points
    -- or fewer from three games, which keeps the cut low.
    when text like 'Points of the team finishing 24th%' then 28

    -- 221 goals in 54 matches, 4.1 a game, against 3.3 and 3.1 in the previous
    -- seasons. The line needs only 234 more from the 90 left, which is 2.6 a game,
    -- well below either previous season's average. Getting under would need the
    -- lowest-scoring stretch this format has produced, by some way.
    when text like 'Total goals in the 144%' then 97

    -- The top eight now holds four: Paris, Liverpool, Real Madrid and Barcelona. Five
    -- needs Bayern (14th) or Man City (10th) to climb in, with no current holder
    -- dropping out. Inter, Man Utd and Porto are all 20th or lower. Close to an even
    -- split between four and five.
    when text like 'Clubs in the top eight%' then 48

    -- Six inside the top 24 at the moment: Club Brugge, Sporting, Shakhtar, PSV,
    -- Galatasaray and LASK, who are 24th on goal difference. Several big-five clubs are
    -- struggling (Lille 0 points, Lens, Leipzig, Napoli and Inter on three), so six is
    -- the median outcome and seven is close behind. The simulation gives 84, shaded
    -- down because the sixth of them, LASK, is only 24th on goal difference, and the
    -- question turns on that one marginal place.
    when text like 'Clubs from outside the big-five%' then 80

    else current_probability
end
where competition = (select id from over_under_competitions where name = 'Champions League 2026-27 league phase')
;

COMMIT;
