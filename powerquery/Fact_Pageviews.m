	let
	    Source = Csv.Document(File.Contents(FilePath & "website_pageviews.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
	    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
	    Typed = Table.TransformColumnTypes(Promoted, {{"website_pageview_id", Int64.Type}, {"created_at", type datetime}, {"website_session_id", Int64.Type}, {"pageview_url", type text}}, "en-US"),
	  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(Typed, "Funnel Step", each if Text.StartsWith([pageview_url], "/lander") or [pageview_url] = "/home" then 1
	else if [pageview_url] = "/products" then 2
	else if Text.StartsWith([pageview_url], "/the-") then 3
	else if [pageview_url] = "/cart" then 4
	else if [pageview_url] = "/shipping" then 5
	else if Text.StartsWith([pageview_url], "/billing") then 6
	else if [pageview_url] = "/thank-you-for-your-order" then 7
	else null), {{"Funnel Step", Int64.Type}})
	in
	    #"Added custom"
