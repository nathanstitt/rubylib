#!/usr/bin/ruby

require 'nas/db'

tot=Money.new
puts '------------------------------'
printf( "%-10s%20s\n",'SONO','Amt' )
puts '------------------------------'
NAS::DB.instance.exec('select a.number as amount ,b.number as sono from package_insurance a, sales_order b where a.sales_order_id = b.id and b.shipped in (
    select so_proc_step.id from so_proc_step where occured > beginning_of_last_month() and occured < end_of_last_month() 
  )').each{ | ( amt,sono ) |
    a=Money.new(amt)
    tot+=a
    printf( "%-10s%20s\n",sono,a.pretty_s )
}
puts '------------------------------'
printf( "TOTAL%25s\n",tot.pretty_s )
puts '------------------------------'
