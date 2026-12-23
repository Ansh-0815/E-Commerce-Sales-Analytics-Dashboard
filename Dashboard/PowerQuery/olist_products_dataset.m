let
    Source = Odbc.Query("dsn=Olist_MySQL", "SELECT * FROM olist_project.olist_products_dataset"),
    Typed = Table.TransformColumnTypes(Source, {
        {"product_id", type text},
        {"product_category_name", type text},
        {"product_name_lenght", Int64.Type},
        {"product_description_lenght", Int64.Type},
        {"product_photos_qty", Int64.Type},
        {"product_weight_g", Int64.Type},
        {"product_length_cm", Int64.Type},
        {"product_height_cm", Int64.Type},
        {"product_width_cm", Int64.Type}
    })
in
    Typed
