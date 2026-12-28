let
    Source = (Parameter as binary) => let
  Source = Csv.Document(Parameter, [Delimiter = ",", Columns = 9, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true])
in
  #"Promoted headers"
in
    Source
