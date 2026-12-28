	let
	  Source = Folder.Files(FilePath & "sessions"),
	  #"Filtered hidden files" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),
	  #"Added custom" = let
	    rootPath = Text.TrimEnd(Value.Metadata(Value.Type(#"Filtered hidden files"))[FileSystemTable.RootPath]?, "\"),
	    combinePaths = (path1, path2) => Text.Combine({Text.TrimEnd(path1, "\"), path2}, "\"),
	    getRelativePath = (path, relativeTo) => Text.Middle(path, Text.Length(relativeTo) + 1)
	in
	    Table.AddColumn(#"Filtered hidden files", "Relative Path", each getRelativePath(combinePaths([Folder Path], [Name]), rootPath), type text),
	  #"Invoke custom function" = Table.AddColumn(#"Added custom", "Transform file", each #"Transform file"([Content])),
	  #"Renamed columns" = Table.RenameColumns(#"Invoke custom function", {{"Relative Path", "Source.Name"}}),
	  #"Removed other columns" = Table.SelectColumns(#"Renamed columns", {"Source.Name", "Transform file"}),
	  #"Expanded table column" = Table.ExpandTableColumn(#"Removed other columns", "Transform file", Table.ColumnNames(#"Transform file"(#"Sample file"))),
	  #"Changed column type" = Table.TransformColumnTypes(#"Expanded table column", {{"website_session_id", Int64.Type}, {"created_at", type datetime}, {"user_id", Int64.Type}, {"is_repeat_session", Int64.Type}, {"utm_source", type text}, {"utm_campaign", type text}, {"utm_content", type text}, {"device_type", type text}, {"http_referer", type text}}),
	  #"Added custom 1" = Table.TransformColumnTypes(Table.AddColumn(#"Changed column type", "Channel_Group", each let
	    s = [utm_source],
	    r = [http_referer],
	    m = (x) => x = null or Text.Trim(x) = "" or Text.Upper(x) = "NULL"
	in
	    if m(s) and m(r) then "Direct"
	    else if m(s) then "Organic Search"
	    else if s = "socialbook" then "Paid Social"
	    else "Paid Search"), {{"Channel_Group", type text}}),
	  #"Added custom 2" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 1", "Channel", each let
	    s = [utm_source],
	    c = [utm_campaign],
	    r = [http_referer],
	    m = (x) => x = null or Text.Trim(x) = "" or Text.Upper(x) = "NULL"
	in
	    if m(s) and m(r) then "Direct"
	    else if m(s) then "Organic Search"
	    else s & " | " & (if m(c) then "n/a" else c)), {{"Channel", type text}}),
	  #"Added custom 3" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 2", "Date", each DateTime.Date([created_at])), {{"Date", type date}}),
	  #"Removed columns" = Table.RemoveColumns(#"Added custom 3", {"Source.Name"})
	in
	  #"Removed columns"
