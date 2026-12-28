	let
	    Source = Csv.Document(File.Contents(FilePath & "order_items.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
	    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
	    Typed = Table.TransformColumnTypes(Promoted, {{"order_item_id", Int64.Type}, {"created_at", type datetime}, {"order_id", Int64.Type}, {"product_id", Int64.Type}, {"is_primary_item", Int64.Type}, {"price_usd", type number}, {"cogs_usd", type number}}, "en-US")
	in
	    Typed
