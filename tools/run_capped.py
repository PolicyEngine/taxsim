"""Use a strict address-space cap (including resident pages) on Linux."""
import argparse
import os
import resource

parser = argparse.ArgumentParser()
parser.add_argument('--rss-gb', type=int, required=True)
parser.add_argument('cmd', nargs=argparse.REMAINDER)
args = parser.parse_args()
limit = args.rss_gb * 1024**3
resource.setrlimit(resource.RLIMIT_AS, (limit,limit))
os.execvp(args.cmd[0],args.cmd)
