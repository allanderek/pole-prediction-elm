-- Update to the 'Champions League 2026-27 league phase' over/under competition,
-- 2 December 2026.
--
-- Records our current view of all ten questions. Nothing resolves yet; every
-- question waits for matchday 8 on 27 January. Data rather than schema, kept here for
-- the same reason as the file that created the competition,
-- sql/champions-league-2026-27-over-under.sql. The previous update was
-- sql/champions-league-2026-27-update-2026-10-22.sql.
--
-- current_probability is the probability, 0 to 100, that the question's outcome is
-- TRUE, which for these questions means OVER.
--
-- THE STATE OF THE LEAGUE PHASE. Five matchdays of eight played, 90 matches of 144.
-- Matchday 6 is 8-9 December, then 19-20 and 27 January.
--
--      1 Real Madrid 15  10 Dortmund 10      19 Man Utd 7        28 Napoli 4
--      2 Paris 13        11 Aston Villa 9    20 Bodø/Glimt 7     29 Lille 4
--      3 Como 12         12 Inter 9          21 LASK 6           30 PSV 4
--      4 Barcelona 12    13 Club Brugge 9    22 Porto 6          31 AEK Athens 3
--      5 Liverpool 12    14 Galatasaray 9    23 RB Leipzig 6     32 Feyenoord 3
--      6 Real Betis 12   15 Bayern 8         24 Villarreal 6     33 Sabah 3
--      7 Arsenal 11      16 Fenerbahçe 8     25 Roma 5           34 Lens 3
--      8 Man City 10     17 Stuttgart 7      26 Shakhtar 4       35 Slavia Prague 1
--      9 Sporting CP 10  18 Atleti 7         27 Viking 4         36 Slovan 0
--
-- HOW THE NUMBERS WERE ARRIVED AT. A simulation of the remaining 54 matches, 40,000
-- times over, with Poisson goals from team strengths: goals for and against so far,
-- shrunk towards the average, times a reputation prior, perturbed in each simulated
-- season. The five English clubs play their real remaining fixtures; for everyone
-- else the opponents are drawn at random, which is the main weakness, as it misses
-- the top clubs meeting each other. Figures are the simulation's unless a comment
-- says otherwise.

BEGIN TRANSACTION;

update over_under_questions
set current_probability = case
    -- 7th on 11 after drawing with Dortmund. Real Madrid at home, Betis away, Sabah at
    -- home. Six clubs are above them, all on 12 or more, so a top-four finish needs
    -- them to pass at least three. The simulation gives 82.
    when text like 'Arsenal''s league-phase%' then 80

    -- 8th on 10, level with Sporting and Dortmund, after a 2-2 with Napoli. Barcelona
    -- and Lens away, Sporting at home. The simulation gives 59.
    when text like 'Manchester City''s league-phase%' then 60

    -- 5th on 12. Porto at home, Inter away, Lens at home. Three points above 10th, and
    -- the fixtures are kind apart from Inter. The simulation gives 7.
    when text like 'Liverpool''s league-phase%' then 8

    -- 19th on 7 after 3-2 against Roma and 2-2 in Lisbon. Leipzig and Bayern at home,
    -- Villarreal away. Sixteenth needs them to climb past about three clubs. The
    -- simulation gives 65.
    when text like 'Manchester United''s league-phase%' then 63

    -- 11th on 9, but two straight defeats, and Paris and Dortmund at home before
    -- Slavia away. Three points clear of 21st. Losing all three is the main way under.
    -- The simulation gives 8.
    when text like 'Aston Villa''s league-phase%' then 8

    -- 8th has 10 now and needs 16. Eight clubs are on 10 or more and six of them on 12
    -- or more, so it needs most of them to pick up another four to six points. The
    -- simulation gives 79, shaded down because it lets the top clubs play average
    -- opponents rather than each other.
    when text like 'Points of the team finishing eighth%' then 70

    -- 24th has 6 now and needs 10, four points from three games, with eleven clubs on
    -- four to seven points. The simulation gives 26.
    when text like 'Points of the team finishing 24th%' then 27

    -- 338 in 90 matches, 3.76 a game. The line needs 117 from the remaining 54, 2.17 a
    -- game.
    when text like 'Total goals in the 144%' then 99

    -- Five in the top eight now: Real Madrid, Paris, Barcelona, Liverpool and Man
    -- City, with City only 8th. Bayern (15th) and Inter (12th) could come the other
    -- way, against Como, Betis and Arsenal. The simulation gives 67.
    when text like 'Clubs in the top eight%' then 65

    -- Seven inside the top 24: Sporting, Club Brugge, Galatasaray, Fenerbahçe,
    -- Bodø/Glimt, LASK and Porto. Two would have to drop out with none coming in. The
    -- simulation gives 96, shaded down because LASK and Porto are 21st and 22nd.
    when text like 'Clubs from outside the big-five%' then 90

    else current_probability
end
where competition = (select id from over_under_competitions where name = 'Champions League 2026-27 league phase')
  and outcome is null
;

COMMIT;
