module Components.Navbar exposing (view)

import Helpers.Classes
import Helpers.Http
import Html exposing (Html)
import Html.Attributes as Attributes
import Model exposing (Model)
import Route exposing (Route)
import Types.FormulaE
import Types.FormulaOne


view : Model key -> Html msg
view model =
    let
        viewLink : String -> Route -> Html msg
        viewLink label route =
            viewLinkWith [] label route

        viewLinkWith : List (Html.Attribute msg) -> String -> Route -> Html msg
        viewLinkWith attributes label route =
            Html.li
                []
                [ Html.a
                    (Route.href route
                        :: Helpers.Classes.active (model.route == route)
                        :: attributes
                    )
                    [ Html.text label ]
                ]

        profileOrLoginLink : Html msg
        profileOrLoginLink =
            case Helpers.Http.toMaybe model.userStatus of
                Just user ->
                    -- Long usernames are truncated by the stylesheet, the title gives the whole name.
                    viewLinkWith
                        [ Attributes.class "navbar-username"
                        , Attributes.title user.username
                        ]
                        user.username
                        Route.Profile

                Nothing ->
                    viewLink "Login / Register" Route.Login
    in
    Html.aside
        []
        [ Html.nav
            []
            [ Html.ul
                []
                [ viewLink "About" Route.Home
                , viewLink "Formula One" (Route.formulaOneSeason Types.FormulaOne.currentSeason)
                , viewLink "Formula E" (Route.formulaESeason Types.FormulaE.currentSeason)
                , viewLink "Over/Under" Route.OverUnder
                , profileOrLoginLink
                ]
            ]
        ]
