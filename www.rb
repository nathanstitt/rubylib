module NAS

module WWW

    def WWW.link( url, enclosed )
	"<a href=\"#{url}\">#{enclosed}</a>"
    end

    def WWW.spacer( width,height )
	"<img src=\"/mngd/c.gif\" width=\"#{width}\" height=\"#{height}\" alt=\"spacer\">"
    end

    def WWW.link_if( cond, url, image )
	if cond
	    WWW.link( url, image.urlify )
	else
	    WWW.spacer( image.height, image.width )
	end
    end

    def WWW.nl2br( txt )
	txt.gsub( "\n",'<br>')
    end
end

end
