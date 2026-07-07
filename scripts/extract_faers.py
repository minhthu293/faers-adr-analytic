import ijson
import csv
import glob
import os
import time

def extract_safe(d, path, default=""):
    """Extract nested dictionary path, e.g. path=['patient', 'patientonsetage']"""
    current = d
    for key in path:
        if isinstance(current, dict) and key in current:
            current = current[key]
        else:
            return default
    return current if current is not None else default

def main():
    # Get the absolute path of the directory containing the script
    script_dir = os.path.dirname(os.path.abspath(__file__))
    # The data directory is one level up, inside 'data'
    data_dir = os.path.join(os.path.dirname(script_dir), 'data')
    search_pattern = os.path.join(data_dir, '**', 'drug-event-*.json')
    
    json_files = sorted(glob.glob(search_pattern, recursive=True))
    
    if not json_files:
        print(f"No JSON files found matching the pattern: {search_pattern}")
        return

    # Open CSV files to store the combined data of all 4 quarters
    reports_csv_path = os.path.join(data_dir, 'reports.csv')
    drugs_csv_path = os.path.join(data_dir, 'drugs.csv')
    reactions_csv_path = os.path.join(data_dir, 'reactions.csv')

    with open(reports_csv_path, 'w', newline='', encoding='utf-8') as f_reports, \
         open(drugs_csv_path, 'w', newline='', encoding='utf-8') as f_drugs, \
         open(reactions_csv_path, 'w', newline='', encoding='utf-8') as f_reactions:

        reports_writer = csv.writer(f_reports)
        drugs_writer = csv.writer(f_drugs)
        reactions_writer = csv.writer(f_reactions)

        # Write headers
        reports_writer.writerow([
            'report_id', 'receipt_date', 'age', 'age_unit', 'sex',
            'serious', 'serious_death', 'serious_hospitalization'
        ])
        drugs_writer.writerow([
            'report_id', 'drug_name', 'drug_characterization', 'route'
        ])
        reactions_writer.writerow([
            'report_id', 'reaction_term', 'reaction_outcome'
        ])

        total_files = len(json_files)
        total_reports = 0
        start_time = time.time()

        print(f"Starting data extraction from {total_files} JSON files...")

        for idx, file_path in enumerate(json_files, 1):
            file_start = time.time()
            file_reports = 0
            file_size_mb = os.path.getsize(file_path) / (1024 * 1024)
            folder_name = os.path.basename(os.path.dirname(file_path))
            file_name = os.path.basename(file_path)
            
            print(f"[{idx}/{total_files}] Processing {folder_name}/{file_name} ({file_size_mb:.1f} MB)...", flush=True)
            
            try:
                with open(file_path, 'r', encoding='utf-8') as f:
                    # Iterate through items in the 'results' array
                    for report in ijson.items(f, 'results.item'):
                        report_id = report.get('safetyreportid', '')
                        if not report_id:
                            continue
                        
                        total_reports += 1
                        file_reports += 1

                        if file_reports % 10000 == 0:
                            print(f"  ... {file_reports} reports processed in this file", flush=True)

                        # --- Extract for reports.csv ---
                        receipt_date = report.get('receiptdate', report.get('receivedate', ''))
                        serious = report.get('serious', '')
                        serious_death = report.get('seriousnessdeath', '')
                        serious_hosp = report.get('seriousnesshospitalization', '')
                        
                        age = extract_safe(report, ['patient', 'patientonsetage'])
                        age_unit = extract_safe(report, ['patient', 'patientonsetageunit'])
                        sex = extract_safe(report, ['patient', 'patientsex'])

                        reports_writer.writerow([
                            report_id, receipt_date, age, age_unit, sex,
                            serious, serious_death, serious_hosp
                        ])

                        # --- Extract for drugs.csv ---
                        patient = report.get('patient', {})
                        drugs = patient.get('drug', [])
                        if isinstance(drugs, list):
                            for d in drugs:
                                # Prefer medicinalproduct, fallback to active substance name
                                drug_name = d.get('medicinalproduct', '')
                                if not drug_name:
                                    drug_name = extract_safe(d, ['activesubstance', 'activesubstancename'])
                                
                                drug_char = d.get('drugcharacterization', '')
                                
                                # Route could be in drugadministrationroute or openfda.route
                                route = d.get('drugadministrationroute', '')
                                if not route:
                                    routes = extract_safe(d, ['openfda', 'route'], [])
                                    if isinstance(routes, list) and len(routes) > 0:
                                        route = routes[0]

                                drugs_writer.writerow([
                                    report_id, drug_name, drug_char, route
                                ])

                        # --- Extract for reactions.csv ---
                        reactions = patient.get('reaction', [])
                        if isinstance(reactions, list):
                            for r in reactions:
                                reaction_term = r.get('reactionmeddrapt', '')
                                reaction_outcome = r.get('reactionoutcome', '')

                                reactions_writer.writerow([
                                    report_id, reaction_term, reaction_outcome
                                ])
            except Exception as e:
                print(f"  [ERROR] Failed to process {file_path}: {e}")

            elapsed = time.time() - file_start
            print(f"  -> Finished {folder_name}/{file_name}. Processed {file_reports} reports in {elapsed:.1f}s.")

    total_time = time.time() - start_time
    print(f"\nExtraction complete! Total reports processed: {total_reports}")
    print(f"Total execution time: {total_time:.1f} seconds.")

if __name__ == '__main__':
    main()
