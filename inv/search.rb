
module NAS

module INV

class Search


    class Result
	attr_accessor :db_pk, :title, :short_descrip, :drawer, :thumbnail
    end

    def empty?
	@results.empty?
    end

    SEARCH   = LocalConfig::SEARCH::SEARCH_BIN
#ITE_ROOT     + '/search/htsearch -c ' + NAS::LocalConfig::SITE_CONF + 'htdig.conf '
    REGEX    = Regexp.new( /(\d+)\/(\d+)$/ )
    NO_FIND_REGEX  = Regexp.new( /NOFINDUM/ )
    IS_SKU_REGEX = Regexp.new( /^[0-9]{4,}/ )
    ERR_REGEX = Regexp.new( /htsearch detected an error/ )
    attr_reader :total_size, :first, :last, :current_page, :total_pages, :results

    def is_sku_code( word )
	( ( word =~ IS_SKU_REGEX ) && ( ! word.include? ' ' ) && ( word.length < 10 ) )
    end

    def initialize( words )
	@results = Array.new
	if is_sku_code( words )
	    do_item_search( words )
	else
	    do_htsearch( NAS::WWW::CGI.escape( words ) )
	end
    end

    def do_item_search( word )
	sql=<<-EOS
	SELECT
	distinct(item.id),web_file.location,web_file.height,web_file.width,web_file.descrip,
	item.title,item.short_descrip,item.drawer_id
	from sku
	inner join ( sku_items 
		    join item on ( item.id=sku_items.item ) 
		    left join ( item_file join web_file on item_file.web_file=web_file.id and web_file.file_type=2 )
		    on ( item_file.item=sku_items.item ) 
		    )
	on ( sku_items.sku=sku.id ) 
	where sku.code like '#{DB.quote(word,false)}%' or sku.code like '#{DB.quote('WEB'+word,false)}%'
	EOS
	res = DB.instance.exec( sql )

	res.each do | row |
	    sr = Result.new
	    sr.db_pk=row[0]
	    sr.thumbnail=NAS::LightWeightWebFile.new( *row.slice( 1...5 ) )
	    sr.drawer= NAS::INV::ItemDrawer.get( row[ 7 ] )
	    sr.title = row[5]
	    sr.short_descrip = row[6]
	    @results.push(sr)
	end

	@last = @total_size = @results.size
	@first = 1
	@current_page = 1
	@total_pages = 1
    end

    def do_htsearch( words )
	command = SEARCH + ' \'words=' + words
	command += '&page=' + $r['page'].first if $r.has_key? 'page'
	command += '\''
	$stderr.puts command
	res = `#{command}`
	raise NAS::Error::Std.new( 'Sorry, but the search feature is temporarily unavailable, please try again later.', res ) if res =~ ERR_REGEX
	if res !~ NO_FIND_REGEX
	    lines = res.split("\n")
	    @total_size = lines[2].to_i
	    @first = lines[3].to_i
	    @last = lines[4].to_i
	    @current_page = lines[5].to_i
	    (@total_pages,rem) = @total_size.divmod( 10 )
	    if 0 != rem
		@total_pages += 1
	    end
	    current_line = 7
	    for i in 0..( ( lines.size-7 ) / 3 ) - 1
		sr = Result.new
		match = REGEX.match( lines[ current_line ] )
		if ! match || match.length < 3
		    NAS::Error::Log( 'SEARCH', "Unable to parse out url on line #{current_line}\n#{ lines[ current_line ] }\n#{res}" )
		    num_match = (num_match.to_i-1).to_s
		    last = (last.to_i-1).to_s
		    next;
		end
		sr.db_pk = match[2].to_i
		sr.drawer= NAS::INV::ItemDrawer.get( match[1].to_i )
		sr.title         = lines[ current_line+1 ]
		sr.short_descrip = lines[ current_line+2 ]
		sr.thumbnail=INV::Item.get_thumb( match[2].to_i )
		@results.push( sr )
		current_line += 3
	    end
	end
    end



end

end # module INV

end # module NAS
