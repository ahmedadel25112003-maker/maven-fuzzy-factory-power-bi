	let
	    Source = Csv.Document(File.Contents(FilePath & "order_item_refunds.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
	    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
	    Typed = Table.TransformColumnTypes(Promoted, {{"order_item_refund_id", Int64.Type}, {"created_at", type datetime}, {"order_item_id", Int64.Type}, {"order_id", Int64.Type}, {"refund_amount_usd", type number}}, "en-US"),
	  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(Typed, "Date", each DateTime.Date([created_at])), {{"Date", type date}})
	in
	    #"Added custom"
