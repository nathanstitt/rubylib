module NAS

module WWW

class HTML


    def HTML.nl2br( str )
	str.gsub!( "\n", "<br>\n" )
	str
    end

    def HTML.delete_link( url )
	"<a href=\"#{url}\">#{NAS::WWW::IMG_DEL.urlify}</a>"
    end
    
    def HTML.delete_obj( obj )
	delete_link( $h.base_url + obj.db_pk.to_s + '/del' )
    end
end


end # module WWW

end # module NAS

