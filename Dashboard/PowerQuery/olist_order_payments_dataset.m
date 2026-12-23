let
    Source = Odbc.Query("dsn=Olist_MySQL", "SELECT * FROM olist_project.olist_order_payments_dataset"),
    Typed = Table.TransformColumnTypes(Source, {
        {"order_id", type text},
        {"payment_sequential", Int64.Type},
        {"payment_type", type text},
        {"payment_installments", Int64.Type},
        {"payment_value", type number}
    })
in
    Typed
