require 'nas/dbtables/dbtables'
require 'nas/util/email'
require 'nas/inv/sku'

module NAS

module INV

    module XedSKUS

	def XedSKUS.on_date( date )
	    sql="select #{SKU.fields} from sku where sku.id in ( select sku_id from xed_skus where xedon = '#{date.strftime('%Y-%m-%d')}')"
	    res=DB.instance.exec( sql )
	    res.each do | tuple |
		yield INV::SKU.new( Util.DB2Hash( res, tuple ) )
	    end
	end

	def XedSKUS.nightly_run
	    XedSKUS.update
	    XedSKUS.send_notification( [ 'holly@allmed.net', 'nas@allmed.net','rotht@allmed.net'] )
	end

	def XedSKUS.update
            DB.instance.exec( "insert into discontinued_skus ( select sku.id,1 from sku where sku.id not in
							     ( select sku_id from discontinued_skus where discontinued_skus.sku_id = sku.id )
							     and upper(sku.isbn) like '%X%' )" )
            DB.instance.exec( "insert into discontinued_skus ( select sku.id,2 from sku where sku.id not in
							     ( select sku_id from discontinued_skus where discontinued_skus.sku_id = sku.id )
							     and upper(sku.isbn) like '%MD%' )" )
            DB.instance.exec( "insert into discontinued_skus ( select sku.id,3 from sku where sku.id not in
							     ( select sku_id from discontinued_skus where discontinued_skus.sku_id = sku.id )
							     and upper(sku.isbn) like '%AD%' )" )
	end

	def XedSKUS.send_notification( emails )
	    sql=<<-EOS
	    SELECT
	    item.id,
		sku.code,sku.descrip,sku.isbn,sku.on_hand,xed_skus.xedon
		from sku
	    inner join ( sku_items join item on ( item.id=sku_items.item ) ) on ( sku_items.sku=sku.id ) 
	    left join xed_skus on ( xed_skus.sku_id = sku.id )
	    where xed_skus.xedon >= now()-'1 year'::interval
	    order by xed_skus.xedon desc, item.id, sku.code
	    EOS
	    res=DB.instance.exec( sql )
	    count=0
	    msg=last_day=''
	    res.each do | (itemid,code,descrip,isbn,oh,dte) |
		count+=1
		if dte != last_day
		    msg+="<tr><td colspan=\"5\"><b>#{dte}</b></td></tr>\n"
		    last_day=dte
		end
		msg+="<tr><td><a href=\"#{NAS::LocalConfig::SITE_ADDRESS}catalog/item/#{itemid}\">#{itemid}</a></td><td>#{isbn}</td><td>#{oh}</td><td><a href=\"#{NAS::LocalConfig::SITE_ADDRESS}catalog/item/edit/#{itemid}\">#{code}</a></td><td>#{descrip}</td>\n"
	    end
 	    email=NAS::Util::Email.new( 'website@allmed.net', emails.first, 'Xed Skus' )
	    email.cc=emails.slice(1..emails.size)
	    email.body = "<center><h3>#{count} X'ed skus still on website</h3></center" <<
		"<table border=\"0\"><tr><th>Item#</th><th>ISBN</th><th>Onhand</th><th>Code</th><th>Description</th>\n" <<
		msg
	    email.sendHTML
	end

    end # XedSkus



end # INV

end # NAS
