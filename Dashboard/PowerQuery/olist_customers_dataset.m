let
    Source = Odbc.Query("dsn=Olist_MySQL", "SELECT * FROM olist_project.olist_customers_dataset"),
    Typed = Table.TransformColumnTypes(Source, {
        {"customer_id", type text},
        {"customer_unique_id", type text},
        {"customer_zip_code_prefix", Int64.Type},
        {"customer_city", type text},
        {"customer_state", type text}
    })
in
    Typed
