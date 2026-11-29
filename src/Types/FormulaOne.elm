module Types.FormulaOne exposing
    ( Entrant
    , EntrantId
    , Event
    , EventId
    , FormulaOneTeam
    , ScoredPredictionRow
    , Season
    , SeasonLeaderboard
    , SeasonLeaderboardRow
    , SeasonPredictionRow
    , Session
    , SessionId
    , SessionLeaderboard
    , SessionLeaderboardRow
    , TeamId
    , currentChampion
    , currentSeason
    , entrantDecoder
    , eventName
    , eventsDecoder
    , scoredPredictionRowDecoder
    , scoredPredictionRowsToSessionLeaderboard
    , seasonLeaderboardFromSeasonPredictionRows
    , seasonPredictionRowDecoder
    , sessionDecoder
    , sessionLeaderboardToDiscordText
    , teamDecoder
    , teamId
    )

import Dict exposing (Dict)
import Helpers.Decode
import Helpers.Rfc3339
import Json.Decode as Decode exposing (Decoder)
import Json.Decode.Pipeline as Pipeline
import Time
import Types.User


type alias Season =
    String


currentChampion : Types.User.Id
currentChampion =
    5


currentSeason : Season
currentSeason =
    "2026"


type alias EventId =
    Int


type alias Event =
    { id : EventId
    , round : Int
    , name : String
    , isSprint : Bool
    , startTime : Time.Posix
    , finalSessionTime : Time.Posix
    , cancelled : Bool
    }


eventName : Event -> String
eventName event =
    case event.isSprint of
        False ->
            event.name

        True ->
            String.append event.name "🏃"


eventDecoder : Decoder Event
eventDecoder =
    Decode.succeed Event
        |> Pipeline.required "id" Decode.int
        |> Pipeline.required "round" Decode.int
        |> Pipeline.required "name" Decode.string
        |> Pipeline.required "isSprint" Helpers.Decode.intAsBool
        |> Pipeline.required "start_time" Helpers.Rfc3339.decoder
        |> Pipeline.required "last_session_start_time" Helpers.Rfc3339.decoder
        |> Pipeline.required "cancelled" Helpers.Decode.intAsBool


{-| Events in the order they are run, which is the order everything wants them in: the
season's event list, and the previous/next buttons on an event or session page.

The server returns them in whatever order the query happens to produce, which is by id,
so a race added to the calendar later than it is run comes back in the wrong place. This
is the single point at which events enter the program, so sorting here means every
consumer can rely on the order and none of them has to sort again.

Note that only this list decoder is exposed, not `eventDecoder`, so an unsorted list of
events cannot be built by accident.

Sorting on the start time rather than on the round keeps the order right whatever is done
with round numbers, which are only ever displayed.

-}
eventsDecoder : Decoder (List Event)
eventsDecoder =
    Decode.list eventDecoder
        |> Decode.map (List.sortBy (.startTime >> Time.posixToMillis))


type alias SessionId =
    Int


type alias Session =
    { id : SessionId
    , season : Season
    , eventId : EventId
    , name : String
    , half_points : Bool
    , startTime : Time.Posix
    , cancelled : Bool
    , fastestLap : Bool
    }


sessionDecoder : Decoder Session
sessionDecoder =
    Decode.succeed Session
        |> Pipeline.required "id" Decode.int
        |> Pipeline.required "season" Decode.string
        |> Pipeline.required "event" Decode.int
        |> Pipeline.required "name" Decode.string
        |> Pipeline.required "half_points" Helpers.Decode.intAsBool
        |> Pipeline.required "start_time" Helpers.Rfc3339.decoder
        |> Pipeline.required "cancelled" Helpers.Decode.intAsBool
        |> Pipeline.required "fastest_lap" Helpers.Decode.intAsBool


type alias EntrantId =
    Int


type alias Entrant =
    { id : EntrantId
    , number : Int
    , driver : String
    , teamFullName : String
    , teamShortName : String
    , teamPrimaryColor : String
    , teamSecondaryColor : String
    }


entrantDecoder : Decoder Entrant
entrantDecoder =
    Decode.succeed Entrant
        |> Pipeline.required "id" Decode.int
        |> Pipeline.required "number" Decode.int
        |> Pipeline.required "driver_name" Decode.string
        |> Pipeline.required "team_full_name" Decode.string
        |> Pipeline.required "team_short_name" Decode.string
        |> Pipeline.required "team_primary_color" Decode.string
        |> Pipeline.required "team_secondary_color" Decode.string


type alias TeamId =
    Int


type alias FormulaOneTeam =
    { id : TeamId
    , fullname : String
    , shortname : String
    , color : String
    , secondaryColor : String
    }


teamId : FormulaOneTeam -> TeamId
teamId team =
    team.id


teamDecoder : Decoder FormulaOneTeam
teamDecoder =
    Decode.succeed FormulaOneTeam
        |> Pipeline.required "id" Decode.int
        |> Pipeline.required "fullname" Decode.string
        |> Pipeline.required "shortname" Decode.string
        |> Pipeline.required "color" Decode.string
        |> Pipeline.required "secondary_color" Decode.string


type alias ScoredPredictionRow =
    { userId : Maybe Types.User.Id
    , userName : String
    , predictedPosition : Int
    , actualPosition : Maybe Int
    , entrant : Entrant
    , score : Int
    , concordantScore : Int
    }


scoredPredictionRowDecoder : Decoder ScoredPredictionRow
scoredPredictionRowDecoder =
    let
        userId : Decoder (Maybe Types.User.Id)
        userId =
            Decode.oneOf
                [ Helpers.Decode.emptyString Nothing
                , Decode.map Just Decode.int
                ]
    in
    Decode.succeed ScoredPredictionRow
        |> Pipeline.required "user_id" userId
        |> Pipeline.required "user_name" Decode.string
        |> Pipeline.required "predicted_position" Decode.int
        |> Pipeline.required "actual_position" (Decode.nullable Decode.int)
        |> Pipeline.custom entrantDecoder
        |> Pipeline.required "score" Decode.int
        |> Pipeline.required "concordant_score" Decode.int


type alias SessionLeaderboard =
    { results : List Entrant
    , predictions : List SessionLeaderboardRow
    }


type alias SessionLeaderboardRow =
    { userId : Types.User.Id
    , userName : String
    , total : Int
    , concordantScore : Int
    , rows : List ScoredPredictionRow
    }


scoredPredictionRowsToSessionLeaderboard : List ScoredPredictionRow -> SessionLeaderboard
scoredPredictionRowsToSessionLeaderboard rows =
    let
        processRow : ScoredPredictionRow -> Dict Types.User.Id SessionLeaderboardRow -> Dict Types.User.Id SessionLeaderboardRow
        processRow row accumulator =
            case row.userId of
                Nothing ->
                    accumulator

                Just userId ->
                    let
                        updateLeaderboardRow : Maybe SessionLeaderboardRow -> Maybe SessionLeaderboardRow
                        updateLeaderboardRow mRow =
                            case mRow of
                                Just leaderboardRow ->
                                    Just
                                        { leaderboardRow
                                            | total = leaderboardRow.total + row.score
                                            , rows = List.append leaderboardRow.rows [ row ]
                                        }

                                Nothing ->
                                    Just
                                        { userId = userId
                                        , userName = row.userName
                                        , total = row.score
                                        , concordantScore = row.concordantScore
                                        , rows = [ row ]
                                        }
                    in
                    Dict.update userId updateLeaderboardRow accumulator
    in
    { results =
        List.filter (\row -> row.userId == Nothing) rows
            -- Should be in the correct order already
            |> List.sortBy .predictedPosition
            |> List.map .entrant
    , predictions =
        List.foldl processRow Dict.empty rows
            |> Dict.values
            |> List.sortBy .total
            |> List.reverse
    }


{-| A plain-text version of the session leaderboard, suitable for pasting into
a Discord channel. It is wrapped in a code fence so that Discord renders it in a
fixed-width font and the columns line up. Equal totals share a rank, with the
following rank skipped (1, 2, 2, 4).
-}
sessionLeaderboardToDiscordText : String -> SessionLeaderboard -> String
sessionLeaderboardToDiscordText title leaderboard =
    let
        totals : List Int
        totals =
            List.map .total leaderboard.predictions

        rankOf : SessionLeaderboardRow -> Int
        rankOf row =
            1 + List.length (List.filter (\total -> total > row.total) totals)

        maxWidth : List String -> Int
        maxWidth strings =
            List.map String.length strings
                |> List.maximum
                |> Maybe.withDefault 0

        rankWidth : Int
        rankWidth =
            maxWidth (List.map (rankOf >> String.fromInt) leaderboard.predictions)

        nameWidth : Int
        nameWidth =
            maxWidth (List.map .userName leaderboard.predictions)

        totalWidth : Int
        totalWidth =
            maxWidth (List.map String.fromInt totals)

        toLine : SessionLeaderboardRow -> String
        toLine row =
            String.concat
                [ String.padLeft rankWidth ' ' (String.fromInt (rankOf row))
                , ". "
                , String.padRight nameWidth ' ' row.userName
                , "  "
                , String.padLeft totalWidth ' ' (String.fromInt row.total)
                ]
    in
    String.join "\n"
        (List.concat
            [ [ "```", title ]
            , List.map toLine leaderboard.predictions
            , [ "```" ]
            ]
        )


type alias SeasonPredictionRow =
    { userId : Types.User.Id
    , userName : String
    , predictedPosition : Int
    , teamId : TeamId
    , teamName : String
    , teamPrimaryColor : String
    , teamSecondaryColor : String
    , actualTeamName : String
    , actualTeamPrimaryColor : String
    , actualTeamSecondaryColor : String
    , actualPoints : Int
    , difference : Int
    }


seasonPredictionRowDecoder : Decoder SeasonPredictionRow
seasonPredictionRowDecoder =
    Decode.succeed SeasonPredictionRow
        |> Pipeline.required "user_id" Decode.int
        |> Pipeline.required "fullname" Decode.string
        |> Pipeline.required "position" Decode.int
        |> Pipeline.required "team_id" Decode.int
        |> Pipeline.required "team" Decode.string
        |> Pipeline.required "team_primary_color" Decode.string
        |> Pipeline.required "team_secondary_color" Decode.string
        |> Pipeline.required "actual_team_name" Decode.string
        |> Pipeline.required "actual_team_primary_color" Decode.string
        |> Pipeline.required "actual_team_secondary_color" Decode.string
        |> Pipeline.required "actual_total" Decode.int
        |> Pipeline.required "difference" Decode.int


type alias SeasonLeaderboard =
    { predictionDeadline : Time.Posix
    , rows : List SeasonLeaderboardRow
    }


type alias SeasonLeaderboardRow =
    { userId : Types.User.Id
    , userName : String
    , total : Int
    , rows : List SeasonPredictionRow
    }


seasonLeaderboardFromSeasonPredictionRows : Time.Posix -> List SeasonPredictionRow -> SeasonLeaderboard
seasonLeaderboardFromSeasonPredictionRows deadline predictionRows =
    let
        processRow : SeasonPredictionRow -> Dict Types.User.Id SeasonLeaderboardRow -> Dict Types.User.Id SeasonLeaderboardRow
        processRow row accumulator =
            let
                updateLeaderboardRow : Maybe SeasonLeaderboardRow -> Maybe SeasonLeaderboardRow
                updateLeaderboardRow mRow =
                    case mRow of
                        Just leaderboardRow ->
                            Just
                                { leaderboardRow
                                    | total = leaderboardRow.total + row.difference
                                    , rows = List.append leaderboardRow.rows [ row ]
                                }

                        Nothing ->
                            Just
                                { userId = row.userId
                                , userName = row.userName
                                , total = row.difference
                                , rows = [ row ]
                                }
            in
            Dict.update row.userId updateLeaderboardRow accumulator
    in
    { predictionDeadline = deadline
    , rows =
        List.foldl processRow Dict.empty predictionRows
            |> Dict.values
            -- We do not reverse this because actually the lower the difference the better.
            |> List.sortBy .total
    }
