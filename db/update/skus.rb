#!/usr/bin/ruby

require 'nas/db/update'

module NAS
class DB

module Update

    class SKUS < Master

	RENAME_COLS = Hash.new

	FILES = [ 
	    [  'ardata1/arinvt01.dbf', 'arinvt' ]
	]

	
	def rename_dbf_columns
	    RENAME_COLS
	end

	def files
	    FILES
	end

	def export
	    yield 'sku'
	end

	def sql
	    yield [ 'grant perms' , 'GRANT SELECT on arinvt to intranet' ]
	    yield [ 'fix null unitmeasre' , 'update arinvt set unitmeasre = \'\' where unitmeasre is null' ]
	    yield [ 'fix null descrip2', 'update arinvt set descrip2 = \'\' where descrip2 is null' ]
	    yield [ 'fix null isbn', 'update arinvt set isbn = \'\' where isbn is null' ]

	    sql=<<-EOS
	    update sku set
	        descrip = arinvt.descrip2,
		um = arinvt.unitmeasre, 
		price1 = arinvt.price,
		level1 = arinvt.glevel1, 
		price2 = arinvt.price2, 
		level2 = arinvt.glevel2, 
		price3 = arinvt.price3, 
		level3 = arinvt.glevel3, 
		price4 = arinvt.price4, 
		level4 = arinvt.glevel4, 
		price5 = arinvt.price5,
		level5 = arinvt.glevel5, 
		price6 = arinvt.price6, 
		level6 = arinvt.glevel6,
		isbn   = arinvt.isbn,
		on_hand= arinvt.onhand,
	        category=arinvt.category
	    where
	        sku.code = arinvt.item
	    EOS
	    yield [ 'update existing records', sql ]
	    yield [ 'update web_only skus', "update sku set on_hand=web_onhand( code ), isbn=web_isbn(code) where code like 'WEB%'" ]
	    sql=<<-EOS
	    insert into sku 
	        select distinct on(item) nextval( 'sku_seq'), 
		'f',
		item,
		descrip2,
		unitmeasre,
		price,0,
		price2,glevel2,
		price3,glevel3,
		price4,glevel4,
		price5,glevel5,
		price6,glevel6,
		isbn,
		onhand,
                category
	    from 
	        arinvt 
	    where 
	        not exists( select 1 from sku where arinvt.item = sku.code )
	    EOS
	    yield [ 'insert new new records' , sql ]

	    yield [ 'index on item','CREATE INDEX arinvt_indx1 on arinvt( item )']
	end


    end # class SKUS
    
end # module Update
end # class DB
end # module NAS

if __FILE__ == $0
    cu = NAS::DB::Update::SKUS.new
    cu.do { | success,msg | 
	puts msg if ! success
    }
end
