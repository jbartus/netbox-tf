# netbox-tf

Terraform for an ephemeral NetBox demo instance. The instance is wiped and rebuilt
constantly — never migrate, never preserve data, never warn about replacement.

## Running it

Reset with a DB restore, never `terraform destroy`:

    ./scripts/nbc-restore-db.sh        # credentials in scripts/.env

It returns as soon as it POSTs. The restore takes 3-5 minutes and the instance stops
answering partway through, so neither the script exiting nor the API erroring means
anything. Poll until the device count reads 0 three times running:

    sleep 150
    ok=0
    until [ $ok = 3 ]; do
      sleep 5
      c=$(curl -sf -H "Authorization: Token $T" "$U/api/dcim/devices/?limit=1" | jq -r '.count // empty')
      if [ "$c" = 0 ]; then ok=$((ok + 1)); else ok=0; fi
    done

Then `rm -f terraform.tfstate*`.

A cold apply is ~1350 resources and takes about four and a half minutes at the default
parallelism.

## Structure

    main.tf                  shared role ids, two colo modules, floorplans
    modules/colo             site, VLAN group, site-wide vlans/prefixes
      modules/edge-rack      MMR location, panels, rack, 2x MX204, OOB switch
      modules/pod            pod location, panels, spine rack
        modules/compute-rack rack, 2 PDUs, leaf, servers, IPAM, cabling, leaf uplinks
    modules/install          one module type into named bays on one device

## Conventions

Names carry their position: `ewr-pod1-r1-01`, `ewr-pod1-r1-leaf`, `ewr-pod1-spine1`,
`ewr-edge`, `ewr-pod1-net`.

One /24 and one VLAN per compute rack, VID matching the third octet:

    10.1.16.0/24  vid 316   ewr-pod1-r1
      .1          gateway, reserved
      .2 - .9     dhcp pool     (mark_populated + mark_utilized; the dhcp server owns these)
      .10 - .99   servers       (ip range, unmarked - the addresses are real objects)
      .100 - .199 their iLOs    (ip range, unmarked)

Server n is .10+n and its iLO .100+n. The ranges document the halves, they don't
enforce them.

Compute rack layout is `local.slots` — U position paired with PDU outlet so they can't
drift apart, one server group per feed leg.

## Floorplans

Both pods carry a floorplan for Visual Explorer, from the `netbox_physical_geometry`
plugin. Field reference: <https://netboxlabs.com/docs/visual-explorer/floorplans/>

`ewr-pod1` is a 6x4m cage: mesh, sliding door, one row of four between its aisles.
`jfk-pod1` is a 10.2x4.2m slice of a shared hall with no cage, our four racks mid-row;
the neighbouring racks are drawn into the image rather than modelled, since they are
not ours, and the aisles run the full width.

The plugin has no Terraform resources, so `scripts/apply-floorplan.sh` builds the
floorplan, layer, shapes and zones in one pass from a JSON spec — one script rather
than four because local-exec cannot hand the new ids to a later resource. Deleting a
floorplan cascades to its children, so the script deletes and recreates.

Each layout is `floorplans/<location>.json` beside its png, keyed by rack name
because both place their site's edge rack. `terraform_data.floorplans` in main.tf runs
the script over every layout once both sites exist, and again when any json or png
changes.

The `floorplans/*.svg` files are the source; the `.png` beside each is what the
layer takes, as the image field will not accept SVG. Both are committed. Regenerate:

    rsvg-convert -o floorplans/ewr-pod1.png floorplans/ewr-pod1.svg

SVG y runs down while floorplan y runs up: `svg_y = (depth - y) * scale`.

One thing the field reference does not cover: `image_origin_x/y` are pixel offsets
giving where floorplan (0,0) falls within the image. Both rooms fill their image, so
origin_y is `depth * scale`.

## Things that will bite

**Exclusivity.** Cable terminations, rack units and PDU outlets hold one thing each.
Renumbering any of them is destroy-then-create; a plan that looks like a tidy shuffle
fails partway with duplicate-termination or "U27 is already occupied".

**Device type changes.** Terraform plans `device_type_id` as an in-place update, but
NetBox does not re-instantiate components — the device keeps its old interfaces while
reporting the new type. Force replacement.

**Module power ports are declared, not replicated.** allocated_draw belongs to the build,
not the module type, so `modules/install` with `draw` set creates the module with
`replicate_components = false` and declares its ports, named from the template's
`{module}` pattern and the bay position. Modules without `draw` (the NIC) replicate as
normal.

