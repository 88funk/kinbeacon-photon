# Deploy Photon on Render

This deploys Photon 1.0.1 as a separate Docker web service for KinBeacon's address search. The first startup downloads and extracts GraphHopper's prebuilt OpenStreetMap index for Africa, including South Africa. The 15 GB disk retains the index between deploys. The Blueprint selects Frankfurt and a paid 4 GB RAM plan with a 2 GB Java heap. Review the compute and disk charges in Render before creating the service.

1. Commit `../../../findme/render.yaml` and this directory to a Git repository connected to Render. The paths in the Blueprint assume the layout in this repository.
2. In Render, choose **New → Blueprint** and select the repository and branch. Review the proposed `kinbeacon-photon` web service and attached disk, then deploy.
3. Watch the first deploy in **Logs**. Photon starts listening after the index has downloaded and extracted. Render checks `/status` and provides a public HTTPS URL once the service is live.
4. Test the service with a public landmark or suburb and check that the response contains a GeoJSON `features` array.

   ```bash
   curl --fail-with-body --get 'https://YOUR-PHOTON-SERVICE.onrender.com/api/' \
     --data-urlencode 'q=Sandton, Johannesburg' \
     --data-urlencode 'limit=5'
   ```

5. Set the following line in KinBeacon's local `.env`, replacing the hostname with the one Render assigned. Restart Expo and reload the development app. Test **Saved places → Add saved place → Search address**.

   ```dotenv
   EXPO_PUBLIC_ADDRESS_SEARCH_URL=https://YOUR-PHOTON-SERVICE.onrender.com/api/
   ```

The address-search endpoint is public. Review traffic controls before making the service widely available. The startup script reuses the existing index. It does not automatically replace that index when GraphHopper publishes a new dump.
