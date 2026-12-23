let
    Source = Odbc.Query("dsn=Olist_MySQL", "SELECT * FROM olist_project.olist_order_items_dataset"),
    Typed = Table.TransformColumnTypes(Source, {
        {"order_id", type text},
        {"order_item_id", Int64.Type},
        {"product_id", type text},
        {"seller_id", type text},
        {"shipping_limit_date", type datetime},
        {"price", type number},
        {"freight_value", type number}
    })
in
    Typed
