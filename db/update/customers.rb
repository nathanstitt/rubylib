#!/usr/bin/ruby

require 'nas/db/update'

module NAS
class DB
module Update


    class Customers < Master

	RENAME_COLS = Hash[ 'arcust' => 
	    Hash[ 'LIMIT' => 'CLIMIT' ] 
	]

	FILES = [ 
	    [  'ardata1/arcust01.dbf', 'arcust' ]
	]
	
	def rename_dbf_columns
	    RENAME_COLS
	end
	
	def initialize
	    super
	end

	def files
	    FILES
	end

	def export
	    yield 'users'
	end

	def sql
	    yield [ 'fix null pterms','update arcust set pterms=\'Immediate\' where pterms is null']
	    yield [ 'fix non-numeric pricecodes','update arcust set pricecode=1 where ascii(pricecode) > 54 or ascii(pricecode) < 49']
	    yield [ 'fix non-numeric pricelevels','update arcust set level=\'0\' where ascii(level) > 54 or ascii(level) < 48 or level is null']
	    yield [ 'fix null salesmn','update arcust set salesmn=\'\' where salesmn is null']
	    yield [ 'fix tax_cert', 'UPDATE users set tax_cert_expiration = \'1980-01-01\' where tax_cert_expiration < \'1970-01-01\'']
	    yield [ 'fix dups', 'delete from arcust where custno in ( seleCT custno FROM arcust GROUP BY custno HAVING count(*) > 1 )' ]

	    sql=<<-EOS
	    update users set
 	        code = arcust.custno,
		company = arcust.company,
		name = arcust.contact,
		title = arcust.title,
		address1 = arcust.address1,
		address2 = arcust.address2,
		city = arcust.city, 
	        state = arcust.state, 
	        zip = arcust.zip, 
	        phone = arcust.phone, 
	        country = arcust.country, 
	        pricelevel = cast(arcust.pricecode as int), 
	        skulevel = cast(arcust.level as int), 
	        taxrate = arcust.tax,
		credit_limit = arcust.climit,
		acct_balance = arcust.balance,
		payment_terms = arcust.pterms,
		comments = arcust.comment,
		tax_rate = arcust.tax,
		salesman = arcust.salesmn,
		tax_cert_expiration=sbt_date(arcust.texpdate)
	    where
	        users.code = arcust.custno and users.web_only = 'f'
	    EOS
	    yield [ 'update existing records',sql]

	    sql=<<-EOS
	    insert into users
              select distinct on( upper(custno) )
	        nextval( 'users_seq'), 
	        custno,
		company,
		contact,
		address1,
		address2,
		city,
		state,
		zip,
		phone,
		country,
		cast(arcust.pricecode as int),
		cast(arcust.level as int),
		tax,
		climit,
		balance,
		pterms,
		comment,
		tax,
		salesmn,
                sbt_date(arcust.texpdate),
		null, -- email
	        null, -- password
		null, -- ticket
                null, -- timeout
	        now(), -- created on
	        'f',
	        title
	    from 
	        arcust 
	    where 
	        custno is not null
	    and
		not exists( select 1 from users where upper(arcust.custno) = upper(users.code ) )
	    EOS
	    yield ['insert new records', sql ]
	end


    end # class Customers
    


end # module Update
end # class DB
end # module NAS

if __FILE__ == $0
    cu = NAS::DB::Update::Customers.new
    cu.do { | success,msg | 
	puts msg if ! success
    }
end
