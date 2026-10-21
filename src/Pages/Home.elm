module Pages.Home exposing (view)

import Helpers.Http
import Html exposing (Html)
import Html.Attributes as Attributes
import Model exposing (Model)
import Route exposing (Route)
import Types.FormulaE
import Types.FormulaOne


type alias Game =
    { title : String
    , class : String
    , route : Route
    , summary : String
    }


games : List Game
games =
    [ { title = "Formula One"
      , class = "home-game-formula-one"
      , route = Route.formulaOneSeason Types.FormulaOne.currentSeason
      , summary = "Before every qualifying, sprint and race, put the grid in the order you think it will finish. Points for each driver in your top ten that makes the top ten, with more the closer you get to their actual position. There is also a pre-season prediction of the championship."
      }
    , { title = "Formula E"
      , class = "home-game-formula-e"
      , route = Route.formulaESeason Types.FormulaE.currentSeason
      , summary = "For each E-Prix, pick the pole sitter, the podium, the fastest lap, the highest grid climber, the first driver to retire, and whether there will be a safety car."
      }
    , { title = "Over/Under"
      , class = "home-game-over-under"
      , route = Route.OverUnder
      , summary = "Competitions of over/under questions, such as whether a driver will score more or fewer points than a given line by the end of the season. So far mostly motorsport and football, with other sports to come."
      }
    ]


view : Model key -> List (Html msg)
view model =
    let
        viewGame : Game -> Html msg
        viewGame game =
            Html.li
                [ Attributes.class "home-game"
                , Attributes.class game.class
                ]
                [ Html.a
                    [ Route.href game.route ]
                    [ Html.h3 [] [ Html.text game.title ]
                    , Html.p [] [ Html.text game.summary ]
                    , Html.span
                        [ Attributes.class "home-game-cta" ]
                        [ Html.text "Play →" ]
                    ]
                ]

        registerSection : Html msg
        registerSection =
            let
                callToAction : List (Html msg)
                callToAction =
                    case Helpers.Http.toMaybe model.userStatus of
                        Just _ ->
                            []

                        Nothing ->
                            [ Html.p
                                []
                                [ Html.a [ Route.href Route.Register ] [ Html.text "Register" ]
                                , Html.text " or "
                                , Html.a [ Route.href Route.Login ] [ Html.text "log in" ]
                                , Html.text " to start predicting."
                                ]
                            ]
            in
            Html.section
                [ Attributes.class "home-register" ]
                (Html.h2 [] [ Html.text "Joining in" ]
                    :: Html.p
                        []
                        [ Html.text "Anyone can look at the predictions and leaderboards. To make your own predictions you need an account, which needs only a username and password (email is optional), or you can sign in with Google. "
                        , Html.strong [] [ Html.text "We don't use your information for anything" ]
                        , Html.text " other than letting you log in and showing your username on the leaderboards: no emails, no adverts, and it is never shared."
                        ]
                    :: callToAction
                )
    in
    [ Html.header
        [ Attributes.class "home-intro" ]
        [ Html.h1 [] [ Html.text "Pole Prediction" ]
        , Html.p
            [ Attributes.class "home-tagline" ]
            [ Html.text "A free prediction game for Formula One, Formula E and other sports. Predict the results, then see how you stack up on the leaderboards against everyone else." ]
        ]
    , Html.section
        [ Attributes.class "home-games" ]
        [ Html.h2 [] [ Html.text "The games" ]
        , Html.ul [] (List.map viewGame games)
        ]
    , registerSection
    , Html.section
        [ Attributes.class "home-about" ]
        [ Html.h2 [] [ Html.text "About" ]
        , Html.p
            []
            [ Html.text "Pole Prediction is a hobby project of mine, run for fun for friends and anyone else who wants to play. I write about programming, and other things, on "
            , Html.a [ Attributes.href "https://blog.poleprediction.com" ] [ Html.text "my personal blog" ]
            , Html.text "."
            ]
        , Html.p
            []
            [ Html.text "Questions, suggestions, or found a bug? Email me at "
            , Html.a [ Attributes.href "mailto:allan@poleprediction.com" ] [ Html.text "allan@poleprediction.com" ]
            , Html.text "."
            ]
        ]
    ]
