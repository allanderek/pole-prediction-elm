module Components.CopyButton exposing
    ( Config
    , view
    )

{-| A button that copies some text to the clipboard. It is rendered as the
`copy-button` custom element defined in `static/custom-elements.js`, which
creates its own inner button and shows "Copied!" briefly after a copy. The
element is given no children here, so Elm never touches the content it creates.
-}

import Html exposing (Html)
import Html.Attributes as Attributes


type alias Config =
    { label : String
    , text : String
    }


view : Config -> Html msg
view config =
    Html.node "copy-button"
        [ Attributes.attribute "label" config.label
        , Attributes.attribute "text" config.text
        ]
        []
