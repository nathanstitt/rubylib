#!/usr/bin/ruby



require 'nas/db'
require 'nas/inv/item'
require 'nas/inv/sku'



res=NAS::DB.instance.exec("SELECT id,sku_id from sku_collection where item_id = 2538")

res.each do | row |
    begin
	sku=NAS::INV::SKU.new( row[1].to_i )
	items=sku.items
	if ! items.empty?
	    item=sku.items.first
	    cat=item.default_category
	    NAS::DB.instance.exec("update sku_collection set item_id=#{item.db_pk}, category_id=#{cat.db_pk} where id=#{row[0].to_i}")
	end
    rescue NAS::Error::DBErr=>e
	NAS::DB.instance.exec("delete from sku_collection where id=#{row[0].to_i}")
    end
end
