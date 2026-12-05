using ArgParse, Downloads, Cascadia, Gumbo

function parse_commandline()
  s = ArgParseSettings()
  @add_arg_table s begin
    "--verbose", "-v"
      help = "show additional information"
      action = :store_true
    "--download-games", "-d"
      help = "download games from basketball-reference.com"
      action = :store_true
    "--parse-games", "-p"
      help = "parse files with game data"
      action = :store_true
    "--html-dir", "-s"
      help = "directory for storing html files"
      default = "html-data"
    "--years", "-y"
      help = "years to download or parse the data.  This can be a single year or in the form '2020..2022'"
      required = true
    "--output-file", "-f"
      help = "filename of the output"
      default = "nba-data.csv"
  end
  return parse_args(s)
end

function downloadGames(years::UnitRange{Int64},dir::AbstractString,verbose::Bool)
  !isdir(dir) && mkdir(dir)
  for year in years 
    verbose && println("Downloading games for $year")
    if !isfile( "$dir/NBA_$(year)_games.html")
      Downloads.download("https://www.basketball-reference.com/leagues/NBA_$(year)_games.html", 
        "$dir/NBA_$(year)_games.html")
      # delay 4 seconds to not get kicked off the website
      sleep(4)
    end
    year_html_file = parsehtml(read("$dir/NBA_$(year)_games.html", String))
    months = eachmatch(sel"#content > div > div > a", year_html_file.root)

    # create a year directory if it doesn't exist
    !isdir("$dir/$year") && mkdir("$dir/$year")
    for month in months 
      url = month.attributes["href"]
      file = split(url,"/")[3]
      isfile("$dir/$year/$file") && continue
      verbose && println("Download month data for " * Gumbo.text(month))
      Downloads.download("https://www.basketball-reference.com/$url","$dir/$year/$file")
      # delay 4 seconds to not get kicked off the website
      sleep(4)
    end
  end
end

function main()
  parsed_args = parse_commandline()
  # parse the years. 
  m1 = match(r"^(\d{4})..(\d{4})$", parsed_args["years"])
  m2 = match(r"^(\d{4})$", parsed_args["years"])
  isnothing(m1) && isnothing(m2) && error("The format of the years argument is not correct.")
  parsed_args["years"] = !isnothing(m1) ? UnitRange(parse(Int,m1[1]),parse(Int,m1[2])) :
    UnitRange(parse(Int, m2[1]),parse(Int,m2[1]))
  if parsed_args["verbose"]
    println("Parsed args:")
    for (arg, val) in parsed_args
      println("  $arg  =>  $val")
    end
  end

  # call the needed function depending on options
  parsed_args["download-games"] && downloadGames(parsed_args["years"], parsed_args["html-dir"], 
    parsed_args["verbose"])
end

main()