"""The English texts that need a Bangla meaning beside them, in order."""
import json


def texts(d):
    out = []

    def add(*xs):
        for x in xs:
            if x and x not in out:
                out.append(x)

    for s in d['steps']:
        add(s['name'], s['act'], s['differ'], s['note'])
    for g in d['guides']:
        add(g['name'], g['unlike'], g['when'][0], *[l[0] for l in g['lines']], g['differ'])
    for w in d['ways']:
        add(w['title'], *[c['title'] for c in w['choices']])
    return out


if __name__ == '__main__':
    for i, x in enumerate(texts(json.load(open('build/review/data.json')))):
        print(i, x)
