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

    def WWW.tableify( proc, collection, num_columns, cssclass=nil )
	ret = '<table'
	ret+=' class="tclist"' if cssclass
	ret+='>' + "\n<tr>"
	(num,remainder)=collection.size.divmod(num_columns)
	num+=1 if remainder.nonzero?
	count=0
	collection.each do | elem |
	    if count == num
		ret+="</tr><tr>\n"
		count = 0
	    end
	    ret += '<td>'
	    ret += proc.call( elem )
	    ret += "</td>\n"
	    count += 1
	end
	ret+="</tr>\n</table>\n"
	ret
    end
end

end
