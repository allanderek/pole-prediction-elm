-- Update to the 'Formula One 2026 run-in' over/under competition, 2 December 2026,
-- before the final race, Abu Dhabi on 6 December.
--
-- Resolves questions 2 and 5, which can no longer go either way, and records our
-- current view of the four still open. Data rather than schema, kept here for the
-- same reason as the file that created the competition,
-- sql/formula-one-2026-run-in-over-under.sql. The previous update was
-- sql/formula-one-2026-run-in-update-2026-10-04.sql.
--
-- current_probability is the probability, 0 to 100, that the question's outcome is
-- TRUE, which for these questions means OVER.
--
-- THE STATE OF THE SEASON. Twenty-two races run, rounds 1 to 3 and 6 to 24, and one
-- left: Abu Dhabi, with no sprint, so 25 points are still available to a driver and
-- 43 to a team. Figures are from the results recorded in this database.
--
--     Drivers       Antonelli 427, Verstappen 316, Russell 282, Hamilton 275,
--                   Norris 274, Leclerc 258, Piastri 182, Hadjar 126
--     Constructors  Mercedes 709, Ferrari 533, McLaren 456, Red Bull 456,
--                   Racing Bulls 114, Alpine 87, Haas 31, Audi 29, Williams 16,
--                   Aston Martin 7, Cadillac 0
--
-- Grand Prix winners over the last ten races, rounds 15 to 24: Antonelli 4 (15, 16,
-- 20, 24), Verstappen 4 (18, 19, 21, 23), Russell 1 (17), Norris 1 (22).

BEGIN TRANSACTION;

-- Question 2, points margin between first and second over/under 59.5. Antonelli
-- leads Verstappen by 111 with 25 left, so the margin cannot finish below 86 whoever
-- ends up second. Settled OVER by the Qatar Grand Prix on 29 November.
--
-- current_probability is cleared, matching question 4 in the previous update: once
-- outcome is set the scoring uses it and ignores current_probability, so keeping the
-- old figure would only leave a second, stale place for the same fact.
update over_under_questions
set outcome = 1,
    current_probability = null,
    -- Approximately when the race finished, the session having started at 16:00Z.
    resolved_at = '2026-11-29T17:30:00Z'
where competition = (select id from over_under_competitions where name = 'Formula One 2026 run-in')
  and text like 'Points margin between first and second%'
;

-- Question 5, Mercedes' final constructors' points over/under 774.5. After Las Vegas
-- they had 666 with two races left, 86 at most still available, so 752 was the
-- ceiling. Settled UNDER by the Las Vegas Grand Prix on 22 November. They are on 709
-- after Qatar.
update over_under_questions
set outcome = 0,
    current_probability = null,
    -- Approximately when the race finished, the session having started at 04:00Z.
    resolved_at = '2026-11-22T05:30:00Z'
where competition = (select id from over_under_competitions where name = 'Formula One 2026 run-in')
  and text like 'Mercedes'' final constructors%'
;

-- The four still open, all of them settled by Abu Dhabi.
update over_under_questions
set current_probability = case
    -- He has 10, so it comes down to whether he wins Abu Dhabi. He has won 10 of 22,
    -- and 4 of the last 10, the same as Verstappen, but Mercedes were first and second
    -- in Qatar. But with the title already his, a Mercedes one-two is likely to be
    -- handed to Russell, who is 3rd on 282 with Hamilton 7 behind and Norris 8 behind,
    -- and needs the extra 7 points for 3rd more than Antonelli needs an eleventh win.
    -- So he probably has to win a race Russell is not in a position to inherit.
    when text like 'Antonelli''s Grand Prix wins%' then 20

    -- Hamilton is 7 behind, so he needs to outscore Russell by 8 in one race, P2 to
    -- P5 or better. He has finished ahead in four of the last six races, but by 8 or
    -- more in only two of them, and Mercedes look the faster car again after Qatar. A
    -- Russell retirement is most of the remaining chance.
    when text like 'Hamilton''s final points total minus Russell''s%' then 20

    -- 27 clear. Alpine need to outscore them by 28 in one race, something like a
    -- win and a 5th while Racing Bulls blank. Alpine's best finish this season is 5th.
    when text like 'Racing Bulls'' final constructors%' then 99

    -- Still nothing after 22 races, and one left.
    when text like 'Cadillac''s points in 2026%' then 3

    -- Still eight names, the drivers of the top four teams. Two new ones would need
    -- two drivers from outside those teams on the same podium in the last race.
    when text like 'Different drivers on the podium%' then 1

    else current_probability
end
where competition = (select id from over_under_competitions where name = 'Formula One 2026 run-in')
  and outcome is null
;

COMMIT;
