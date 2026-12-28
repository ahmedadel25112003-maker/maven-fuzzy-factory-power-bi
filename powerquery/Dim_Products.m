	let
	    Source = Csv.Document(File.Contents(FilePath & "products.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
	    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
	    Typed = Table.TransformColumnTypes(Promoted, {{"product_id", Int64.Type}, {"created_at", type datetime}, {"product_name", type text}}, "en-US")
	in
	    Typed
