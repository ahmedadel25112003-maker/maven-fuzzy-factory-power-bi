	let
	    Source = Csv.Document(File.Contents(FilePath & "targets.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
	    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
	    Unpivoted = Table.UnpivotOtherColumns(Promoted, {"Year", "Metric"}, "Month", "Target"),
	    NoEmpty = Table.SelectRows(Unpivoted, each [Target] <> null and [Target] <> ""),
	    AddDate = Table.AddColumn(NoEmpty, "Date", each #date(Number.FromText([Year]), List.PositionOf({"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"}, [Month]) + 1, 1), type date),
	    Typed = Table.TransformColumnTypes(AddDate, {{"Target", type number}}, "en-US"),
	    Result = Table.SelectColumns(Typed, {"Date", "Metric", "Target"})
	in
	    Result
