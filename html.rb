module NAS



class HTML


    def HTML.nl2br( str )
	str.gsub!( "\n", "<br>\n" )
	str
    end


end


end # module NAS

