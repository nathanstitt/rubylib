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

    def WWW.AntiSpamify( str )
	ret=''
	str.each_byte{ |b|
	    case rand(3)
	    when 0
		ret+=sprintf('%c',b)
	    when 1
		ret+=sprintf('&#x%x;',b)
	    else
		ret+="&##{b};"
	    end
	}
	return ret
    end

    def WWW.SpamSucks( address,name=nil )
	address+='@allmed.net' if address !~/\@/
	name=address if ! name
	return "<a href=\"#{WWW.AntiSpamify('mailto:'+address)}\">#{WWW.AntiSpamify(name)}</a>"
    end

    def WWW.nl2br( txt )
	txt.gsub( "\n",'<br>')
    end

    def WWW.tableify( proc, collection, num_columns, cssclass=nil )
	ret = '<table'
	ret+=" class=\"#{cssclass}\"" if cssclass
	ret+=">\n<tr>\n"
	(numrows,remainder)=collection.size.divmod(num_columns)
	count=0
	collection.each do | elem |
	    if count == num_columns
		ret+="</tr><tr>\n"
		count = 0
	    end
	    ret += '<td>'
	    ret += proc.call( elem )
	    ret += "</td>\n"
	    count += 1
	end
	if remainder.nonzero?
	    ret+="<td"
	    ret+=" colspan=\"#{num_columns-remainder}\"" if remainder > 1
	    ret+=">&nbsp;</td>"
	end
	ret+="</tr>\n</table>\n"
	ret
    end
end

end
