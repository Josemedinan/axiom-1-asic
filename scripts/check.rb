require 'digest';require 'json'
File.foreach('SHA256SUMS'){|l|sha,p=l.chomp.split('  ',2);raise "Changed #{p}" unless Digest::SHA256.file(p).hexdigest==sha}
r=JSON.parse(File.read('results/readiness.json'));raise 'False readiness' unless r['TAPEOUT_READY']==false
puts 'PASS curated artifact integrity; fabrication approval not claimed'
