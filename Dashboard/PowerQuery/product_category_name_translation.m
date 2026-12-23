let
    Source = Odbc.Query("dsn=Olist_MySQL", "SELECT * FROM olist_project.product_category_name_translation"),
    Typed = Table.TransformColumnTypes(Source, {
        {"product_category_name", type text},
        {"product_category_name_english", type text}
    })
in
    Typed
