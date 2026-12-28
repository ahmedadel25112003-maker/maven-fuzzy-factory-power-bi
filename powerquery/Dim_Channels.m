	let
	  Source = Fact_Sessions,
	  #"Choose columns" = Table.SelectColumns(Source, {"Channel_Group", "Channel"}),
	  #"Removed duplicates" = Table.Distinct(#"Choose columns", {"Channel"})
	in
	  #"Removed duplicates"
