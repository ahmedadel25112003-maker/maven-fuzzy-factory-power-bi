let
  Source = Folder.Files("E:\Project1_MavenFuzzyFactory\Project1_MavenFuzzyFactory\data\source\sessions"),
  #"Filtered hidden files" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),
  Navigation = #"Filtered hidden files"{0}[Content]
in
  Navigation
