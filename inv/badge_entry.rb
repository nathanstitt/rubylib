


module NAS
module INV

module BadgeEntry


    def BadgeEntry.get( item )
	text = DB.instance.singleval( "select entry from badge_entries where item_id = #{item.db_pk}" )
	if text
	   text
	else
	    ''
	end
    end

    def BadgeEntry.set( item, str )
	if DB.instance.singleval( "select item_id from badge_entries where item_id = #{item.db_pk} limit 1" )
	    DB.instance.exec( "update badge_entries set entry=#{DB.quote(str)} where item_id = #{item.db_pk}" )
	else
	    DB.instance.exec( "insert into badge_entries ( item_id,entry ) values ( #{item.db_pk},#{DB.quote(str)} )" )
	end
    end


end
end
end
