	let
	    Source = Csv.Document(File.Contents(FilePath & "orders.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
	    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
	    Typed = Table.TransformColumnTypes(Promoted, {{"order_id", Int64.Type}, {"created_at", type datetime}, {"website_session_id", Int64.Type}, {"user_id", Int64.Type}, {"primary_product_id", Int64.Type}, {"items_purchased", Int64.Type}, {"price_usd", type number}, {"cogs_usd", type number}}, "en-US"),
	  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(Typed, "Date", each DateTime.Date([created_at])), {{"Date", type date}})
	in
	    #"Added custom"
